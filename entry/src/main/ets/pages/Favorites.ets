import { fileIo as fs } from '@kit.CoreFileKit';
import { relationalStore } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import router from '@ohos.router';

interface FavoritePoem {
  id: number;
  title: string;
  author: string;
  category: string;
  content: string;
  preview: string;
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
struct Favorites {
  @State isLoading: boolean = true;
  @State allPoems: Array<FavoritePoem> = [];
  @State poems: Array<FavoritePoem> = [];
  @State statusMessage: string = '正在整理收藏...';
  @State isSearchExpanded: boolean = false;
  @State searchText: string = '';
  @StorageLink('fontSizeScale') fontSizeScale: number = 1.0;
  @StorageLink('isDarkMode') isDarkMode: boolean = true;
  private rdb: relationalStore.RdbStore | undefined = undefined;
  private favoritesTableReady: boolean = false;

  aboutToAppear(): void {
    initDatabase().then(() => {
      getRDB().then((rdb) => {
        this.rdb = rdb;
        this.loadFavorites();
      })
    })
  }

  private c(dark: string, light: string): string { return this.isDarkMode ? dark : light }

  onPageShow(): void {
    this.loadFavorites();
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

  private formatPreview(content: string): string {
    const cleaned = content.replace(/\s+/g, ' ').trim();
    if (cleaned.length <= 40) {
      return cleaned;
    }
    return cleaned.slice(0, 40) + '…';
  }

  private async loadFavorites(): Promise<void> {
    this.isLoading = true;
    this.statusMessage = '正在整理收藏...';

    await this.ensureRdb();

    if (!this.rdb) {
      this.statusMessage = '数据加载失败，请稍后重试';
      this.isLoading = false;
      return;
    }

    const sql = `SELECT w.id,w.title,w.author,w.dataset_key,w.rhythmic,w.content FROM works w
      INNER JOIN favorites f ON w.id = f.work_id
      ORDER BY f.work_id DESC`;

    try {
      const resultSet = await this.rdb.querySql(sql);
      const poems: Array<FavoritePoem> = [];
      try {
        while (resultSet.goToNextRow()) {
          const workId = Number(resultSet.getLong(resultSet.getColumnIndex('id')));
          const category = resultSet.getString(resultSet.getColumnIndex('dataset_key')) ||
            resultSet.getString(resultSet.getColumnIndex('rhythmic')) || '';
          const content = resultSet.getString(resultSet.getColumnIndex('content'));
          poems.push({
            id: workId,
            title: resultSet.getString(resultSet.getColumnIndex('title')),
            author: resultSet.getString(resultSet.getColumnIndex('author')),
            category: category,
            content: content,
            preview: this.formatPreview(content)
          });
        }
      } finally {
        resultSet.close();
      }

      this.allPoems = poems;
      this.filterPoems();
      this.statusMessage = poems.length > 0 ? '已为你收集的诗篇' : '还没有收藏的诗词';
    } catch (error) {
      const bizError = error as BusinessError;
      console.error(`加载收藏失败, code=${bizError?.code}, message=${bizError?.message ?? error}`);
      this.statusMessage = '收藏数据读取失败，请稍后再试';
    } finally {
      this.isLoading = false;
    }
  }

  private async removeFavorite(workId: number): Promise<void> {
    await this.ensureRdb();
    if (!this.rdb) {
      return;
    }
    try {
      await this.rdb.executeSql(`DELETE FROM favorites WHERE work_id = ${workId}`);
      this.allPoems = this.allPoems.filter(poem => poem.id !== workId);
      this.filterPoems();
      if (this.poems.length === 0) {
        this.statusMessage = '还没有收藏的诗词';
      }
    } catch (error) {
      const bizError = error as BusinessError;
      console.error(`取消收藏失败, code=${bizError?.code}, message=${bizError?.message ?? error}`);
    }
  }

  private goToDetail(workId: number): void {
    try {
      // #suppress DeprecatedAPI
      router.pushUrl({
        url: 'pages/PoemDetail',
        params: {
          id: workId.toString(),
        }
      });
    } catch (error) {
      const bizError = error as BusinessError;
      console.error(`跳转详情失败, code=${bizError?.code}, message=${bizError?.message ?? error}`);
    }
  }

  private filterPoems(): void {
    if (!this.searchText.trim()) {
      this.poems = this.allPoems;
    } else {
      const keyword = this.searchText.trim().toLowerCase();
      this.poems = this.allPoems.filter(poem => 
        poem.title.toLowerCase().includes(keyword) || 
        poem.author.toLowerCase().includes(keyword) || 
        poem.content.toLowerCase().includes(keyword)
      );
    }
  }

  build() {
    Column() {
      // 顶部栏
      Row() {
        if (this.isSearchExpanded) {
          Search({ value: this.searchText, placeholder: '搜索收藏的诗词...' })
            .width('85%')
            .height(40)
            .backgroundColor('#0f1f24')
            .placeholderColor('#5b6b73')
            .fontColor('#e5f4f8')
            .onChange((value: string) => {
              this.searchText = value;
              this.filterPoems();
            })
          
          Text('取消')
            .fontColor(accentColor)
            .fontSize(16)
            .margin({ left: 12 })
            .onClick(() => {
              this.isSearchExpanded = false;
              this.searchText = '';
              this.filterPoems();
            })
        } else {
          Text('收藏')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#C46E54')
          Blank()
          Row() {
            Button('🔍')
              .type(ButtonType.Circle)
              .width(40)
              .height(40)
              .fontSize(20)
              .fontColor('#e5f4f8')
              .backgroundColor('transparent')
              .onClick(() => {
                this.isSearchExpanded = true;
              })
          }
          .height(40)
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.End)
        }
      }
      .width('100%')
      .height(72)
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({ top: 24, bottom: 8, left: 24, right: 24 })

      Column() {
        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(32)
              .height(32)

            Text('正在加载收藏...')
              .fontSize(14)
              .fontColor('#96a7af')
              .margin({ top: 12 })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else if (this.poems.length === 0) {
          Column() {
            Text(this.statusMessage)
              .fontSize(16)
              .fontColor('#96a7af')
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          List() {
            ForEach(this.poems, (poem: FavoritePoem) => {
              ListItem() {
                Row() {
                  Column() {
                    Text(poem.title)
                      .fontSize(22 * this.fontSizeScale)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(this.c('#e5f4f8','#1f2937'))
                    Text(poem.author)
                      .fontSize(14 * this.fontSizeScale)
                      .fontColor(this.c('#96a7af','#6b7280'))
                      .margin({ top: 6 })
                  }
                  .layoutWeight(1)

                  Text('›')
                    .fontSize(20 * this.fontSizeScale)
                    .fontColor('#5b6b73')
                }
                .padding({ top: 18, bottom: 18 })
                .onClick(() => {
                  this.goToDetail(poem.id);
                })
              }
            }, (item: FavoritePoem) => item.id.toString())
          }
          .margin({ left: 24, right: 24 })
        }
      }
      .layoutWeight(1)
      .width('100%')
      
      // 底部导航
      Row() {
        Column() {
          Text('📖')
            .fontSize(22)
            .fontColor('#cbd5e1')
          Text('诗词')
            .fontSize(12)
            .fontColor('#cbd5e1')
        }
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          // #suppress DeprecatedAPI
          router.replaceUrl({ url: 'pages/Index' });
        })

        Column() {
          Text('🔖')
            .fontSize(22)
            .fontColor(accentColor)
          Text('收藏')
            .fontSize(12)
            .fontColor(accentColor)
        }
        .alignItems(HorizontalAlign.Center)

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
          router.replaceUrl({ url: 'pages/Me' })
        })
      }
      .height(64)
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(this.c('#0d1a1f','#ffffff'))
      .border({ width: 0.5, color: this.c('#0a2a35','#e5e7eb') })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.c('#101d22','#f7f9fb'))
    .padding({ bottom: 0 })
  }
}
