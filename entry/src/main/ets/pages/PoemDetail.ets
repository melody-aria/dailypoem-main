import { fileIo as fs } from '@kit.CoreFileKit';
import { relationalStore } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import router from '@ohos.router';

interface PoemDetailData {
  id: number;
  title: string;
  author: string;
  dynasty?: string;
  category: string;
  rhythmic?: string;
  content: string;
}

const accentColor = '#13b6ec';
const backgroundColor = '#101d22';

let context = AppStorage.get('context') as UIContext;
let UiAbilityContent = context.getHostContext() as common.UIAbilityContext;
let RDBDirectory = UiAbilityContent.databaseDir;
let resource = UiAbilityContent.resourceManager;

const DB_NAME = 'poetry.db';

async function initDatabase(): Promise<void> {
  const targetDir = `${RDBDirectory}/rdb`;
  const targetFile = targetDir + '/' + DB_NAME;

  try {
    await fs.mkdir(targetDir, true);
  } catch (error) {
    let code = (error as BusinessError).code;
    let message = (error as BusinessError).message;
    console.error(`新建沙箱目录失败, error code: ${code}, message: ${message}.`);
  }

  try {
    const exists = await fs.access(targetDir + '/' + DB_NAME);
    if (exists) {
      return;
    }
  } catch (error) {
    let code = (error as BusinessError).code;
    let message = (error as BusinessError).message;
    console.error(`检查目录是否存在失败, error code: ${code}, message: ${message}.`);
  }

  try {
    const rawFileDescriptor = await resource.getRawFd(DB_NAME);
    const sourceFd = rawFileDescriptor.fd;
    const sourceOffset = rawFileDescriptor.offset;
    const sourceLength = rawFileDescriptor.length;

    const destFile = fs.openSync(targetFile, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
    const BUFFER_SIZE: number = 1024 * 1024;
    let buffer: ArrayBuffer = new ArrayBuffer(BUFFER_SIZE);
    let totalRead: number = 0;

    while (totalRead < sourceLength) {
      const chunk = Math.min(BUFFER_SIZE, sourceLength - totalRead);
      const readLength = fs.readSync(sourceFd, buffer, {
        offset: sourceOffset + totalRead,
        length: chunk,
      });
      if (readLength <= 0) {
        throw new Error('读取 rawfile 失败');
      }
      fs.writeSync(destFile.fd, buffer, { offset: totalRead, length: readLength });
      totalRead += readLength;
    }
  } catch (error) {
    let code = (error as BusinessError).code;
    let message = (error as BusinessError).message;
    console.error(`拷贝数据失败, error code: ${code}, message: ${message}.`);
  }
}

async function getRDB(): Promise<relationalStore.RdbStore | undefined> {
  let result: relationalStore.RdbStore | undefined = undefined;

  const STORE_CONFIG: relationalStore.StoreConfig = {
    name: DB_NAME,
    securityLevel: relationalStore.SecurityLevel.S1
  };

  try {
    result = await relationalStore.getRdbStore(UiAbilityContent, STORE_CONFIG);
  } catch (error) {
    let code = (error as BusinessError).code;
    let message = (error as BusinessError).message;
    console.error(`获取 RdbStore 失败, error code: ${code}, message: ${message}.`);
  }
  return result;
}

@Entry
@Component
struct PoemDetail {
  @State poemId: number | undefined = undefined;
  @State poem: PoemDetailData | undefined = undefined;
  @State isLoading: boolean = true;
  @State statusMessage: string = '正在加载...';
  @State isFavorite: boolean = false;
  @StorageLink('fontSizeScale') fontSizeScale: number = 1.0;
  @StorageLink('isDarkMode') isDarkMode: boolean = true;

  private rdb: relationalStore.RdbStore | undefined = undefined;
  private favoritesTableReady: boolean = false;

  aboutToAppear(): void {
    // #suppress DeprecatedAPI
    const params = router.getParams() as Record<string, string>;
    const idParam = params?.id;
    if (idParam) {
      const parsed = Number.parseInt(idParam, 10);
      if (!Number.isNaN(parsed)) {
        this.poemId = parsed;
      }
    }

    if (this.poemId === undefined) {
      this.statusMessage = '未找到要展示的诗词';
      this.isLoading = false;
      return;
    }

    initDatabase().then(() => {
      getRDB().then((rdb) => {
        this.rdb = rdb;
        this.loadPoem();
      })
    })
  }

  private c(dark: string, light: string): string { return this.isDarkMode ? dark : light }

  onPageShow(): void {
    if (this.poemId !== undefined) {
      this.loadFavoriteStatus(this.poemId);
    }
  }

  private async ensureRdb(): Promise<void> {
    if (!this.rdb) {
      const STORE_CONFIG: relationalStore.StoreConfig = {
        name: DB_NAME,
        securityLevel: relationalStore.SecurityLevel.S1,
      };
      try {
        this.rdb = await relationalStore.getRdbStore(UiAbilityContent, STORE_CONFIG);
      } catch (error) {
        const bizError = error as BusinessError;
        console.error(`获取 RdbStore 失败, code=${bizError?.code}, message=${bizError?.message ?? error}`);
      }
    }

    await this.initializeFavoritesTable();
  }

  private async initializeFavoritesTable(): Promise<void> {
    if (this.favoritesTableReady) {
      return;
    }
    if (!this.rdb) {
      return;
    }
    try {
      await this.rdb.executeSql('CREATE TABLE IF NOT EXISTS favorites (work_id INTEGER PRIMARY KEY)');
      this.favoritesTableReady = true;
    } catch (error) {
      const bizError = error as BusinessError;
      console.error(`初始化收藏表失败, code=${bizError?.code}, message=${bizError?.message ?? error}`);
    }
  }

  private async loadFavoriteStatus(workId: number): Promise<void> {
    await this.ensureRdb();
    if (!this.rdb) {
      return;
    }
    try {
      const resultSet = await this.rdb.querySql(`SELECT 1 FROM favorites WHERE work_id = ${workId} LIMIT 1`);
      try {
        this.isFavorite = resultSet.goToNextRow();
      } finally {
        resultSet.close();
      }
    } catch (error) {
      const bizError = error as BusinessError;
      console.error(`查询收藏状态失败, code=${bizError?.code}, message=${bizError?.message ?? error}`);
      this.isFavorite = false;
    }
  }

  private async toggleFavorite(): Promise<void> {
    if (this.poemId === undefined) {
      return;
    }
    await this.ensureRdb();
    if (!this.rdb) {
      return;
    }
    const workId = this.poemId;
    const sql = this.isFavorite
      ? `DELETE FROM favorites WHERE work_id = ${workId}`
      : `INSERT OR REPLACE INTO favorites(work_id) VALUES(${workId})`;
    try {
      await this.rdb.executeSql(sql);
      this.isFavorite = !this.isFavorite;
    } catch (error) {
      const bizError = error as BusinessError;
      console.error(`切换收藏状态失败, code=${bizError?.code}, message=${bizError?.message ?? error}`);
    }
  }

  private async loadPoem(): Promise<void> {
    if (this.poemId === undefined) {
      return;
    }

    this.isLoading = true;
    this.statusMessage = '正在寻觅诗篇...';

    await this.ensureRdb();

    if (!this.rdb) {
      this.statusMessage = '数据加载失败，请稍后重试';
      this.isLoading = false;
      return;
    }

    const sql = `SELECT w.id,w.title,w.author,w.dataset_key,w.rhythmic,w.content,d.name AS dynasty FROM works w LEFT JOIN datasets d ON (w.source_file = d.path OR w.source_file LIKE '%' || d.path || '%' OR d.path LIKE '%' || w.source_file || '%') WHERE w.id = ${this.poemId} LIMIT 1`;

    try {
      const resultSet = await this.rdb.querySql(sql);
      try {
        if (!resultSet.goToNextRow()) {
          this.statusMessage = '未找到这首诗词';
          this.poem = undefined;
          this.isFavorite = false;
          return;
        }

        const datasetKey = resultSet.getString(resultSet.getColumnIndex('dataset_key')) || '';
        const rhythmicVal = resultSet.getString(resultSet.getColumnIndex('rhythmic')) || '';

        this.poem = {
          id: this.poemId,
          title: resultSet.getString(resultSet.getColumnIndex('title')),
          author: resultSet.getString(resultSet.getColumnIndex('author')),
          dynasty: resultSet.getString(resultSet.getColumnIndex('dynasty')),
          category: datasetKey,
          rhythmic: rhythmicVal,
          content: resultSet.getString(resultSet.getColumnIndex('content')),
        };

        await this.loadFavoriteStatus(this.poemId);
        this.statusMessage = '诗篇已就绪';
      } finally {
        resultSet.close();
      }
    } catch (error) {
      const bizError = error as BusinessError;
      console.error(`加载诗词失败, code=${bizError?.code}, message=${bizError?.message ?? error}`);
      this.statusMessage = '诗词读取失败，请稍后再试';
    } finally {
      this.isLoading = false;
    }
  }

  private getPoemLines(text: string): string[] {
    const parts = text
      .split(/\r?\n+/)
      .map(item => item.trim())
      .filter(item => item.length > 0);
    const result: string[] = [];
    let carry = '';
    for (let i = 0; i < parts.length; i++) {
      const p = parts[i];
      if (p.length <= 1) {
        carry += p;
      } else {
        if (carry.length > 0) {
          result.push(carry + p);
          carry = '';
        } else {
          result.push(p);
        }
      }
    }
    if (carry.length > 0) {
      if (result.length > 0) {
        result[result.length - 1] = result[result.length - 1] + carry;
      } else {
        result.push(carry);
      }
    }
    return result;
  }

  private getPlainLen(s: string): number {
    if (!s) {
      return 0;
    }
    return Array.from(s.replace(/[，。！？；、：\s]/g, '')).length;
  }

  private predominantForm(lines: string[]): number {
    let c5 = 0;
    let c7 = 0;
    for (let i = 0; i < lines.length; i++) {
      const n = this.getPlainLen(lines[i]);
      if (n >= 4 && n <= 6) {
        c5++;
      } else if (n >= 6 && n <= 8) {
        c7++;
      }
    }
    if (c5 >= c7 && c5 > 0) {
      return 5;
    }
    if (c7 > c5 && c7 > 0) {
      return 7;
    }
    return 0;
  }

  private combinePairs(lines: string[]): string[] {
    const out: string[] = [];
    for (let i = 0; i < lines.length; i += 2) {
      const a = lines[i] ?? '';
      const b = lines[i + 1] ?? '';
      if (!b) {
        out.push(a);
      } else {
        out.push(`${a}${b}`);
      }
    }
    return out;
  }

  private wrapLong(line: string): string[] {
    const idx = line.indexOf('，');
    if (idx > 0) {
      const left = line.substring(0, idx + 1);
      const right = line.substring(idx + 1);
      return [left, right];
    }
    const n = this.getPlainLen(line);
    if (n <= 16) {
      return [line];
    }
    const mid = Math.floor(line.length / 2);
    return [line.substring(0, mid), line.substring(mid)];
  }

  private splitBySentence(text: string): string[] {
    const out: string[] = [];
    let buf = '';
    const arr = Array.from(text);
    for (let i = 0; i < arr.length; i++) {
      const ch = arr[i];
      buf += ch;
      if ('。！？'.indexOf(ch) !== -1) {
        out.push(buf);
        buf = '';
      } else if ('，；、'.indexOf(ch) !== -1) {
        out.push(buf);
        buf = '';
      }
    }
    if (buf.trim().length > 0) {
      out.push(buf);
    }
    return out;
  }

  private getDisplayPoemLines(text: string): string[] {
    const base = this.getPoemLines(text);
    const form = this.predominantForm(base);
    if (form === 5 || form === 7) {
      const combined = this.combinePairs(base);
      const out: string[] = [];
      for (let i = 0; i < combined.length; i++) {
        const line = combined[i];
        const len = this.getPlainLen(line);
        if (len > 16) {
          const wrapped = this.wrapLong(line);
          for (let j = 0; j < wrapped.length; j++) {
            out.push(wrapped[j]);
          }
        } else {
          out.push(line);
        }
      }
      return out;
    }
    const irregular = this.splitBySentence(text);
    return irregular.length > 0 ? irregular : base;
  }

  private mapDynastyToken(token: string): string {
    switch (token) {
      case 'tang': return '唐';
      case 'song': return '宋';
      case 'tangsong': return '唐宋';
      case 'han': return '汉';
      case 'jin': return '晋';
      case 'weijin': return '魏晋';
      case 'preqin': return '先秦';
      case 'qin': return '秦';
      case 'zhou': return '周';
      case 'chu': return '楚';
      case 'yuan': return '元';
      case 'ming': return '明';
      case 'qing': return '清';
      case 'shijing': return '诗经';
      default: return token;
    }
  }

  private formatDynasty(key: string | undefined, rhythmic?: string | undefined): string {
    if (!key) {
      return '';
    }
    const k = key.toLowerCase();
    if (k === 'tangsong' || k === 'songtang') {
      return rhythmic && rhythmic.trim().length > 0 ? '宋' : '唐';
    }
    const single = this.mapDynastyToken(k);
    if (single !== k) {
      return single;
    }
    const tokens = k.split(/[-_+\s]+/).filter(t => t.length > 0);
    if (tokens.length > 1) {
      let out = '';
      for (let i = 0; i < tokens.length; i++) {
        const cn = this.mapDynastyToken(tokens[i]);
        out += (i > 0 ? '·' : '') + cn;
      }
      return out;
    }
    return key;
  }

  private goBack(): void {
    // #suppress DeprecatedAPI
    router.back();
  }

  build() {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        Row() {
          Button('‹ 返回')
            .type(ButtonType.Normal)
            .fontSize(16 * this.fontSizeScale)
            .fontColor('#C46E54')
            .backgroundColor('transparent')
            .padding({ left: 8, right: 8 })
            .onClick(() => {
              this.goBack();
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)

        Text('诗词详情')
          .fontSize(26 * this.fontSizeScale)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.c('#e5f4f8','#1f2937'))
      }
      .width('100%')
      .padding({ top: 24, bottom: 16, left: 24, right: 24 })

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(32)
            .height(32)

          Text(this.statusMessage)
            .fontSize(14)
            .fontColor('#7B6E62')
            .margin({ top: 12 })
        }
        .width('100%')
        .height('80%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (!this.poem) {
        Column() {
          Text(this.statusMessage)
            .fontSize(16)
            .fontColor('#7B6E62')
            .textAlign(TextAlign.Center)

          Button('返回上一页')
            .type(ButtonType.Capsule)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor('#3E5F5B')
            .margin({ top: 24 })
            .onClick(() => {
              this.goBack();
            })
        }
        .width('100%')
        .height('70%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        Scroll() {
          Column() {
            Text(`《${this.poem.title}》`)
              .fontSize(28 * this.fontSizeScale)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.c('#e5f4f8','#1f2937'))
              .textAlign(TextAlign.Center)

            Text(this.poem.dynasty ? `〔${this.poem.dynasty}〕${this.poem.author}` : (this.poem.category ? `〔${this.formatDynasty(this.poem.category, this.poem.rhythmic)}〕${this.poem.author}` : this.poem.author))
              .fontSize(15 * this.fontSizeScale)
              .fontColor(this.c('#96a7af','#6b7280'))
              .textAlign(TextAlign.Center)
              .margin({ top: 8 })

            if (this.poem.rhythmic) {
              Text(`#${this.poem.rhythmic}`)
                .fontSize(12 * this.fontSizeScale)
                .fontColor(this.c('#86d3f4','#2563eb'))
                .textAlign(TextAlign.Center)
                .padding({ left: 12, right: 12, top: 5, bottom: 5 })
                .margin({ top: 15 })
                .backgroundColor(this.c('#16323a','#e6eef8'))
                .borderRadius(12)
            }

            ForEach(this.getDisplayPoemLines(this.poem.content), (line: string, i: number) => {
              Text(line)
                .fontSize(22 * this.fontSizeScale)
                .fontColor(this.c('#e5f4f8','#111827'))
                .lineHeight(34 * this.fontSizeScale)
                .textAlign(TextAlign.Center)
                .margin({ top: i === 0 ? 24 : 10 })
            }, (line: string, i: number) => `${i}-${line}`)

            Button(this.isFavorite ? '已收藏' : '收藏')
              .type(ButtonType.Capsule)
              .fontSize(16)
              .fontColor(this.c('#e5f4f8','#0f172a'))
              .backgroundColor(this.c('#0a2a35','#e5e7eb'))
              .margin({ top: 28 })
              .onClick(() => {
                this.toggleFavorite();
              })
          }
          .padding({ left: 24, right: 24, bottom: 32 })
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.c('#101d22','#f7f9fb'))
    .padding({ bottom: 24 })
  }
}
