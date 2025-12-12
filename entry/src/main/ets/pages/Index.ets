import { fileIo as fs } from '@kit.CoreFileKit';
import { relationalStore } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import router from '@ohos.router';

// 诗词数据接口（映射数据库 works 表）
interface PoemResponse {
  id?: number; // 作品 ID
  dataset_key?: string; // 数据集 key
  dynasty?: string; // 朝代（datasets.name）
  author: string; // 作者
  title: string; // 标题
  rhythmic: string; // 韵律
  content: string; // 诗词内容
  notes_json?: string; // 注释 JSON
}

type NotesJson = string | NotesJsonObject | Array<NotesJson> | null;

interface NotesJsonObject {
  title?: string;
  note?: string;
  content?: string;
  text?: string;
  meaning?: string;
  desc?: string;
  explain?: string;
  annotation?: string;
  value?: string;
  translation?: string;
  analysis?: string;
  summary?: string;
  remark?: string;
  intro?: string;
}

const accentColor = '#C46E54';
const backgroundColor = '#101d22';

let context = AppStorage.get('context') as UIContext;
let UiAbilityContent = context.getHostContext() as common.UIAbilityContext;
let RDBDirectory = UiAbilityContent.databaseDir;
let resource = UiAbilityContent.resourceManager;

const DB_NAME = "poetry.db"

async function initDatabase(): Promise<void> {
  const targetDir = `${RDBDirectory}/rdb`; // /data/app/el2/100/database/com.liyin.dailypoem/entry/rdb/poetry.db
  const targetFile = targetDir + '/' + DB_NAME; // /data/app/el2/100/database/com.liyin.dailypoem/entry/rdb/poetry.db

  try {
    // 1. 确保沙箱目录存在
    await fs.mkdir(targetDir, true);
  } catch (error) {
    let code = (error as BusinessError).code;
    let message = (error as BusinessError).message;
    console.error(`新建沙箱目录失败, error code: ${code}, message: ${message}.`);
  }

  try {
    // 2. 检查沙箱目录下是否有 poetry.db 文件
    const exists = await fs.access(targetDir + '/' + DB_NAME);
    console.log("检查 poetry.db 文件是否存在：", exists)

    if (exists) {
      return;
    }
  } catch (error) {
    let code = (error as BusinessError).code;
    let message = (error as BusinessError).message;
    console.error(`检查目录是否存在失败, error code: ${code}, message: ${message}.`);
  }

  try {
    // 3. 复制 poetry.db 文件到沙箱目录
    // 获取 poetry.db 的 descriptor 信息
    const rawFileDescriptor = await resource.getRawFd(DB_NAME);
    const sourceFd = rawFileDescriptor.fd;
    const sourceOffset = rawFileDescriptor.offset;
    const sourceLength = rawFileDescriptor.length;
    console.log("获取 poetry.db 的 descriptor 信息", { sourceFd, sourceOffset, sourceLength })

    const destFile = fs.openSync(targetFile, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
    console.log("打开目标文件", destFile.fd)

    const BUFFER_SIZE: number = 1024 * 1024; // 1MB 
    let buffer: ArrayBuffer = new ArrayBuffer(BUFFER_SIZE);
    // 记录已经在源文件读出的字节数
    let totalRead: number = 0;

    console.log("开始循环拷贝数据...")
    while (totalRead < sourceLength) {
      // 计算本次读取的字节数, 最后一次读取时可能不足 BUFFER_SIZE，所以需要取最小值
      const chunk = Math.min(BUFFER_SIZE, sourceLength - totalRead);
      console.log("本次读取的字节数", chunk)
      // 读取源文件数据到 buffer 中
      const readLength = fs.readSync(sourceFd, buffer, {
        offset: sourceOffset + totalRead,
        length: chunk,
      });
      console.log("读取的字节数", buffer)
      if (readLength <= 0) {
        throw new Error('读取 rawfile 失败');
      }
      console.log("写入的字节数", readLength)
      // 将 buffer 中的数据写入目标文件
      fs.writeSync(destFile.fd, buffer, { offset: totalRead, length: readLength });
      totalRead += readLength;
    }
    console.log("拷贝数据完成, 累计读取的字节数", totalRead)
  } catch (error) {
    let code = (error as BusinessError).code;
    let message = (error as BusinessError).message;
    console.error(`拷贝数据失败, error code: ${code}, message: ${message}.`);
  }
}

async function getRDB(): Promise<relationalStore.RdbStore | undefined> {
  console.log("获取 RdbStore...")
  let result: relationalStore.RdbStore | undefined = undefined;

  const STORE_CONFIG: relationalStore.StoreConfig = {
    name: DB_NAME,
    securityLevel: relationalStore.SecurityLevel.S1
  };

  try {
    result = await relationalStore.getRdbStore(UiAbilityContent, STORE_CONFIG);
    console.log("获取 RdbStore 成功", result)
  } catch (error) {
    let code = (error as BusinessError).code;
    let message = (error as BusinessError).message;
    console.error(`获取 RdbStore 失败, error code: ${code}, message: ${message}.`);
  }
  return result;
}

PersistentStorage.PersistProp('fontSizeScale', 1.0);

@Entry
@Component
struct Index {
  @State isLoading: boolean = false;
  @State currentPoem: PoemResponse | undefined = undefined;
  @State statusMessage: string = '正在加载诗词...';
  @State isFavorite: boolean = false;
  @StorageLink('isDarkMode') isDarkMode: boolean = true;
  @StorageLink('fontSizeScale') fontSizeScale: number = 1.0;
  @State isNotesExpanded: boolean = false;
  @State noteEntries: string[] = [];
  private rdb: relationalStore.RdbStore | undefined = undefined;
  private totalPoemCount: number | undefined = undefined;
  private currentPoemId: number | undefined = undefined;
  private favoritesTableReady: boolean = false;

  private c(dark: string, light: string): string {
    return this.isDarkMode ? dark : light;
  }

  // 组件即将出现时初始化数据库并加载诗词
  aboutToAppear(): void {
    initDatabase().then(() => {
      getRDB().then((rdb) => {
        this.rdb = rdb;
        let savedPoem: PoemResponse | undefined = undefined;
        try {
          savedPoem = AppStorage.get('currentPoem') as PoemResponse;
        } catch (_error) {
          savedPoem = undefined;
        }
        if (savedPoem && savedPoem.content && savedPoem.title) {
          this.currentPoem = savedPoem;
          this.currentPoemId = savedPoem.id;
          this.noteEntries = this.extractNotes(savedPoem.notes_json);
          this.isNotesExpanded = false;
          this.statusMessage = '诗情画意已就绪';
          if (this.currentPoemId !== undefined) {
            this.loadFavoriteStatus(this.currentPoemId);
          }
        } else {
          this.loadRandomPoem();
        }
      })
    })
  }

  onPageShow(): void {
    if (this.currentPoemId !== undefined) {
      this.loadFavoriteStatus(this.currentPoemId);
    }
  }

  private async handleButtonClick() {
    this.loadRandomPoem();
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
        let code = (error as BusinessError).code;
        let message = (error as BusinessError).message;
        console.error(`获取 RdbStore 失败, error code: ${code}, message: ${message}.`);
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
    if (this.currentPoemId === undefined) {
      return;
    }
    await this.ensureRdb();
    if (!this.rdb) {
      return;
    }
    const workId = this.currentPoemId;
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

  private async loadRandomPoem(): Promise<void> {
    this.isLoading = true;
    this.statusMessage = '正在从典籍中唤醒千年诗韵...';
    this.isNotesExpanded = false;
    this.noteEntries = [];

    try {
      await this.ensureRdb();

      if (!this.rdb) {
        throw new Error('RdbStore 初始化失败');
      }

      if (this.totalPoemCount === undefined) {
        const countResult = await this.rdb.querySql('SELECT COUNT(1) AS count FROM works');
        try {
          if (countResult.goToNextRow()) {
            this.totalPoemCount = countResult.getLong(countResult.getColumnIndex('count'));
          }
        } catch (error) {
          const queryErr = error as BusinessError;
          console.error(`Query failed, code is ${queryErr?.code},message is ${queryErr?.message ?? error}`);
        } finally {
          countResult.close();
        }
      }

      if (!this.totalPoemCount || this.totalPoemCount <= 0) {
        this.statusMessage = '未找到诗词数据';
        this.currentPoem = undefined;
        this.currentPoemId = undefined;
        this.isFavorite = false;
        this.noteEntries = [];
        this.isNotesExpanded = false;
        return;
      }

      const randomIndex = Math.floor(Math.random() * this.totalPoemCount);
      const sql = `SELECT w.id,w.dataset_key,w.author,w.title,w.rhythmic,w.content,w.notes_json,d.name AS dynasty FROM works w LEFT JOIN datasets d ON (w.source_file = d.path OR w.source_file LIKE '%' || d.path || '%' OR d.path LIKE '%' || w.source_file || '%') LIMIT 1 OFFSET ${randomIndex}`;
      const resultSet = await this.rdb.querySql(sql);

      try {
        if (!resultSet.goToNextRow()) {
          this.statusMessage = '未找到诗词数据';
          this.currentPoem = undefined;
          this.currentPoemId = undefined;
          this.isFavorite = false;
          this.noteEntries = [];
          this.isNotesExpanded = false;
          return;
        }

        const workId = resultSet.getLong(resultSet.getColumnIndex('id'));
        this.currentPoemId = Number(workId);
        let notesJsonValue: string | undefined = undefined;
        try {
          const notesIndex = resultSet.getColumnIndex('notes_json');
          const rawNotes = resultSet.getString(notesIndex);
          if (rawNotes && rawNotes.trim().length > 0) {
            notesJsonValue = rawNotes;
          }
        } catch (error) {
          console.warn('读取 notes_json 失败', error);
        }

        this.currentPoem = {
          id: this.currentPoemId,
          content: resultSet.getString(resultSet.getColumnIndex('content')),
          title: resultSet.getString(resultSet.getColumnIndex('title')),
          author: resultSet.getString(resultSet.getColumnIndex('author')),
          rhythmic: resultSet.getString(resultSet.getColumnIndex('rhythmic')),
          dataset_key: resultSet.getString(resultSet.getColumnIndex('dataset_key')),
          dynasty: resultSet.getString(resultSet.getColumnIndex('dynasty')),
          notes_json: notesJsonValue
        };
        AppStorage.setOrCreate('currentPoem', this.currentPoem);
        await this.loadFavoriteStatus(this.currentPoemId);
        this.noteEntries = this.extractNotes(this.currentPoem?.notes_json);
        this.isNotesExpanded = false;
        this.statusMessage = '诗情画意已就绪';
      } catch (error) {
        const queryErr = error as BusinessError;
        console.error(`Query failed, code is ${queryErr?.code},message is ${queryErr?.message ?? error}`);
      }
      finally {
        resultSet.close();
      }
    } catch (error) {
      const businessErr = error as BusinessError;
      console.error(`随机抽取诗词失败, code=${businessErr?.code}, message=${businessErr?.message ?? error}`);
      this.statusMessage = '诗词唤醒失败，稍后再试';
      this.noteEntries = [];
      this.isNotesExpanded = false;
    } finally {
      this.isLoading = false;
    }
  }

  private getFormattedDate(): string {
    const now = new Date();
    const week = ['日', '一', '二', '三', '四', '五', '六'];
    return `${now.getFullYear()}年${now.getMonth() + 1}月${now.getDate()}日 · 星期${week[now.getDay()]}`;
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

  private getVisualCharCount(s: string): number {
    if (!s) {
      return 0;
    }
    return Array.from(s).filter(ch => ch !== ' ').length;
  }

  private getAlignedPoemLines(text: string): string[] {
    const lines = this.getPoemLines(text);
    if (lines.length === 0) {
      return [];
    }
    const maxLen = lines.reduce((m, l) => {
      const n = this.getVisualCharCount(l);
      return n > m ? n : m;
    }, 0);
    const padChar = '　';
    return lines.map((l) => {
      const n = this.getVisualCharCount(l);
      const diff = Math.max(0, maxLen - n);
      const left = Math.floor(diff / 2);
      const right = diff - left;
      const leftPad = left > 0 ? padChar.repeat(left) : '';
      const rightPad = right > 0 ? padChar.repeat(right) : '';
      return `${leftPad}${l}${rightPad}`;
    });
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
    for (let i = 0; i < Array.from(text).length; i++) {
      const ch = Array.from(text)[i];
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

  

  private extractNotes(rawNotes?: string): string[] {
    if (!rawNotes) {
      return [];
    }
    const trimmed = rawNotes.trim();
    if (!trimmed) {
      return [];
    }
    try {
      const parsed = JSON.parse(trimmed) as NotesJson;
      const flattened = this.flattenNotes(parsed);
      if (flattened.length > 0) {
        return flattened;
      }
    } catch (_error) {
      // ignore and fallback to plain-text parsing
    }
    return trimmed
      .split(/\r?\n+/)
      .map(item => item.trim())
      .filter(item => item.length > 0);
  }

  private flattenNotes(value: NotesJson): string[] {
    if (value === null || value === undefined) {
      return [];
    }
    if (typeof value === 'string') {
      const cleaned = value.trim();
      return cleaned.length > 0 ? [cleaned] : [];
    }
    if (Array.isArray(value)) {
      const result: string[] = [];
      value.forEach((item) => {
        const normalized = this.flattenNotes(item);
        if (normalized.length > 0) {
          result.push(...normalized);
        }
      });
      return result;
    }
    return this.normalizeNoteObject(value);
  }

  private normalizeNoteObject(obj: NotesJsonObject): string[] {
    const output: string[] = [];
    const pushUnique = (value: string) => {
      const cleaned = value.trim();
      if (cleaned.length > 0 && output.indexOf(cleaned) === -1) {
        output.push(cleaned);
      }
    };

    const title = typeof obj.title === 'string' ? obj.title.trim() : '';
    const candidateValues: Array<string | undefined> = [
      obj.note,
      obj.content,
      obj.text,
      obj.meaning,
      obj.desc,
      obj.explain,
      obj.annotation,
      obj.value,
      obj.translation,
      obj.analysis,
      obj.summary,
      obj.remark,
      obj.intro
    ];
    let body = '';
    for (let index = 0; index < candidateValues.length; index++) {
      const value = candidateValues[index];
      if (typeof value === 'string' && value.trim().length > 0) {
        body = value.trim();
        break;
      }
    }

    if (!body) {
      const allValues = Object.values(obj) as Array<string | undefined>;
      for (let index = 0; index < allValues.length; index++) {
        const value = allValues[index];
        if (typeof value === 'string' && value.trim().length > 0) {
          body = value.trim();
          break;
        }
      }
    }

    if (title && body) {
      pushUnique(`${title}：${body}`);
    } else {
      if (title) {
        pushUnique(title);
      }
      if (body) {
        pushUnique(body);
      }
    }

    const collectedValues = Object.values(obj) as Array<string | undefined>;
    for (let index = 0; index < collectedValues.length; index++) {
      const value = collectedValues[index];
      if (typeof value === 'string' && value.trim().length > 0) {
        pushUnique(value);
      }
    }

    if (output.length === 0) {
      const fallbackJson = JSON.stringify(obj);
      if (fallbackJson !== '{}' && fallbackJson.length > 0) {
        pushUnique(fallbackJson);
      }
    }

    return output;
  }

  build() {
    Column() {
      Stack() {
        // 主内容滚动层
        Scroll() {
        Column() {
          Column() {
            Text('今日诗词')
              .fontSize(26 * this.fontSizeScale)
              .fontWeight(FontWeight.Bold)
              .fontColor(accentColor)
              .letterSpacing(2)
              .textAlign(TextAlign.Center)

            Text(this.getFormattedDate())
              .fontSize(14 * this.fontSizeScale)
              .fontColor('#6B6054')
              .margin({ top: 6 })
              .textAlign(TextAlign.Center)

            Text(this.statusMessage)
              .fontSize(12 * this.fontSizeScale)
              .fontColor('#8A7E72')
              .margin({ top: 10 })
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .padding({ top: 20, bottom: 16 })

          Column() {
            if (this.currentPoem) {
              Text(`《${this.currentPoem.title}》`)
                .fontSize(28 * this.fontSizeScale)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.c('#e5f4f8', '#2C2118'))
                .textAlign(TextAlign.Center)
                .margin({ bottom: 10 })

              Text(this.currentPoem.dynasty ? `〔${this.currentPoem.dynasty}〕${this.currentPoem.author}` : this.currentPoem.author)
                .fontSize(15 * this.fontSizeScale)
                .fontColor('#B9C6CF')
                .textAlign(TextAlign.Center)
                .margin({ bottom: 14 })

              Divider()
                .strokeWidth(1)
                .color('#E3D9CD')
                .margin({ bottom: 14 })

              // 移除固定高度，根据内容自适应
              Column() {
                ForEach(this.getDisplayPoemLines(this.currentPoem.content), (line: string, i: number) => {
                  Text(line)
                    .fontSize(24 * this.fontSizeScale)
                    .fontColor(this.isDarkMode ? '#E5E9EF' : '#111827')
                    .textAlign(TextAlign.Center)
                    .lineHeight(36 * this.fontSizeScale)
                    .fontWeight(FontWeight.Medium)
                    .margin({ top: i === 0 ? 20 : 10, bottom: 0 })
                }, (line: string, i: number) => `${i}-${line}`)
              
                if (this.currentPoem.rhythmic) {
                  Text(`#${this.currentPoem.rhythmic}`)
                    .fontSize(12)
                    .fontColor('#86d3f4')
                    .padding({
                      left: 12,
                      right: 12,
                      top: 5,
                      bottom: 5
                    })
                    .margin({ top: 15 })
                    .backgroundColor('#16323a')
                    .borderRadius(12)
                }
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
              .margin({ bottom: 20 })

              

              

              Text('— 与你共赏风雅 —')
                .fontSize(12)
                .fontColor('#8A7E72')
                .textAlign(TextAlign.Center)
                .margin({ top: 12 })
            } else {
              Column() {
                Text('月华入怀·诗意待启')
                  .fontSize(20)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#7B6E62')
                  .textAlign(TextAlign.Center)

                Text('正在从典籍中唤醒千年诗韵...')
                  .fontSize(14)
                  .fontColor('#8A7E72')
                  .margin({ top: 18 })
                  .textAlign(TextAlign.Center)
              }
              .width('100%')
              .padding({ top: 40, bottom: 40 })
            }
          }
          .width('100%')
          .padding({
            left: 24,
            right: 24,
            top: 20,
            bottom: 20
          })
          .backgroundColor(this.isDarkMode ? '#0d1a1f' : '#ffffff')
          .border({ width: 0.5, color: this.isDarkMode ? '#0a2a35' : '#e5e7eb' })
          .borderRadius(24)
          .shadow({
            radius: 22,
            color: '#14000000',
            offsetX: 0,
            offsetY: 10
          })

          

          if (this.isLoading) {
            Row() {
              LoadingProgress()
                .width(24)
                .height(24)
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .margin({ top: 12 })
          }

          Button(this.isLoading ? '正在唤起诗句...' : '换一换')
            .width('100%')
            .height(50)
            .fontSize(18)
            .fontColor(this.isDarkMode ? '#e5f4f8' : '#0f172a')
            .type(ButtonType.Capsule)
            .backgroundColor(this.isDarkMode ? '#0a2a35' : '#e5e7eb')
            .shadow({
              radius: 18,
              color: '#1B000000',
              offsetX: 0,
              offsetY: 8
            })
            .enabled(!this.isLoading)
            .margin({ top: 20 })
            .onClick(() => {
              this.handleButtonClick();
            })

          // 底部操作改为悬浮导航，见 Stack 末尾新增 overlay
        }
        .alignItems(HorizontalAlign.Center)
        .padding({
          left: 24,
          right: 24,
          top: 12,
          bottom: 24
        })
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)

        Row() {
          Button(this.isFavorite ? '♥' : '♡')
            .type(ButtonType.Circle)
            .width(40)
            .height(40)
            .fontSize(20)
            .fontColor(this.isDarkMode ? (this.isFavorite ? '#e5f4f8' : '#cbd5e1') : (this.isFavorite ? '#0f172a' : '#6b7280'))
            .backgroundColor(this.isDarkMode ? '#0a2a35' : '#e5e7eb')
            .borderRadius(20)
            .onClick(() => {
              this.toggleFavorite();
            })
        }
        .width('100%')
        .height(56)
        .justifyContent(FlexAlign.Start)
        .alignItems(VerticalAlign.Center)
        .padding({ left: 16, top: 8 })
        .position({ x: 0, y: 0 })
        .hitTestBehavior(HitTestMode.Transparent)
        .zIndex(999)

        // 顶部右侧搜索按钮
        Row() {
          Button('🔍')
            .type(ButtonType.Circle)
            .width(40)
            .height(40)
            .fontSize(20)
            .fontColor('#e5f4f8')
            .backgroundColor('transparent')
            .onClick(() => {
              router.pushUrl({ url: 'pages/Search' })
            })
        }
        .width('100%')
        .height(56)
        .justifyContent(FlexAlign.End)
        .alignItems(VerticalAlign.Center)
        .padding({ right: 16, top: 8 })
        .position({ x: 0, y: 0 })
        .hitTestBehavior(HitTestMode.Transparent)
        .zIndex(999)

      }
      .width('100%')
      .layoutWeight(1)

      // 底部导航栏
      Row() {
        Column() {
          Text('📖')
            .fontSize(22)
            .fontColor('#13b6ec')
          Text('诗词')
            .fontSize(12)
            .fontColor('#13b6ec')
        }
        .alignItems(HorizontalAlign.Center)

        Column() {
          Text('🔖')
            .fontSize(22)
            .fontColor('#cbd5e1')
          Text('收藏')
            .fontSize(12)
            .fontColor('#cbd5e1')
        }
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          router.replaceUrl({ url: 'pages/Favorites' });
        })

        Column() {
          Text('👤')
            .fontSize(22)
            .fontColor('#cbd5e1')
          Text('我')
            .fontSize(12)
            .fontColor('#cbd5e1')
        }
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          router.replaceUrl({ url: 'pages/Me' });
        })
      }
      .height(72)
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(this.isDarkMode ? '#0d1a1f' : '#ffffff')
      .border({ width: 0.5, color: this.isDarkMode ? '#0a2a35' : '#e5e7eb' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.isDarkMode ? '#101d22' : '#f7f9fb')
  }
}
