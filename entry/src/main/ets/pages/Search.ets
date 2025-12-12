import { fileIo as fs } from '@kit.CoreFileKit'
import { relationalStore } from '@kit.ArkData'
import { BusinessError } from '@kit.BasicServicesKit'
import { common } from '@kit.AbilityKit'
import router from '@ohos.router'

interface SearchResultItem {
  id: number
  title: string
  author: string
  dynasty?: string
  snippet?: string
}

const accentColor = '#13b6ec'
const backgroundColor = '#101d22'
const highlightColor = '#d64545'

let context = AppStorage.get('context') as UIContext
let UiAbilityContent = context.getHostContext() as common.UIAbilityContext
let RDBDirectory = UiAbilityContent.databaseDir
let resource = UiAbilityContent.resourceManager

const DB_NAME = 'poetry.db'

async function initDatabase(): Promise<void> {
  const targetDir = `${RDBDirectory}/rdb`
  const targetFile = targetDir + '/' + DB_NAME

  try {
    await fs.mkdir(targetDir, true)
  } catch (error) {
    let code = (error as BusinessError).code
    let message = (error as BusinessError).message
    console.error(`新建沙箱目录失败, error code: ${code}, message: ${message}.`)
  }

  try {
    const exists = await fs.access(targetDir + '/' + DB_NAME)
    if (exists) {
      return
    }
  } catch (error) {
    let code = (error as BusinessError).code
    let message = (error as BusinessError).message
    console.error(`检查目录是否存在失败, error code: ${code}, message: ${message}.`)
  }

  try {
    const rawFileDescriptor = await resource.getRawFd(DB_NAME)
    const sourceFd = rawFileDescriptor.fd
    const sourceOffset = rawFileDescriptor.offset
    const sourceLength = rawFileDescriptor.length

    const destFile = fs.openSync(targetFile, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE)
    const BUFFER_SIZE: number = 1024 * 1024
    let buffer: ArrayBuffer = new ArrayBuffer(BUFFER_SIZE)
    let totalRead: number = 0

    while (totalRead < sourceLength) {
      const chunk = Math.min(BUFFER_SIZE, sourceLength - totalRead)
      const readLength = fs.readSync(sourceFd, buffer, {
        offset: sourceOffset + totalRead,
        length: chunk,
      })
      if (readLength <= 0) {
        throw new Error('读取 rawfile 失败')
      }
      fs.writeSync(destFile.fd, buffer, { offset: totalRead, length: readLength })
      totalRead += readLength
    }
  } catch (error) {
    let code = (error as BusinessError).code
    let message = (error as BusinessError).message
    console.error(`拷贝数据失败, error code: ${code}, message: ${message}.`)
  }
}

async function getRDB(): Promise<relationalStore.RdbStore | undefined> {
  let result: relationalStore.RdbStore | undefined = undefined

  const STORE_CONFIG: relationalStore.StoreConfig = {
    name: DB_NAME,
    securityLevel: relationalStore.SecurityLevel.S1
  }

  try {
    result = await relationalStore.getRdbStore(UiAbilityContent, STORE_CONFIG)
  } catch (error) {
    let code = (error as BusinessError).code
    let message = (error as BusinessError).message
    console.error(`获取 RdbStore 失败, error code: ${code}, message: ${message}.`)
  }
  return result
}

@Entry
@Component
struct SearchPage {
  @State keyword: string = ''
  @State isLoading: boolean = false
  @State results: Array<SearchResultItem> = []
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  private rdb: relationalStore.RdbStore | undefined = undefined

  private c(dark: string, light: string): string {
    return this.isDarkMode ? dark : light
  }

  aboutToAppear(): void {
    initDatabase().then(() => {
      getRDB().then((rdb) => {
        this.rdb = rdb
      })
    })
  }

  private async ensureRdb(): Promise<void> {
    if (!this.rdb) {
      const STORE_CONFIG: relationalStore.StoreConfig = {
        name: DB_NAME,
        securityLevel: relationalStore.SecurityLevel.S1,
      }
      try {
        this.rdb = await relationalStore.getRdbStore(UiAbilityContent, STORE_CONFIG)
      } catch (error) {
        let code = (error as BusinessError).code
        let message = (error as BusinessError).message
        console.error(`获取 RdbStore 失败, error code: ${code}, message: ${message}.`)
      }
    }
  }

  private escapeLike(input: string): string {
    return input.replace(/%/g, '\\%').replace(/_/g, '\\_').replace(/'/g, "''")
  }

  private buildSnippet(content: string, kw: string): string {
    const text = content || ''
    const idx = text.toLowerCase().indexOf(kw.toLowerCase())
    if (idx < 0) {
      const clean = text.replace(/\s+/g, ' ').trim()
      return clean.length <= 80 ? clean : clean.slice(0, 80) + '…'
    }
    const start = Math.max(0, idx - 20)
    const end = Math.min(text.length, idx + kw.length + 60)
    const seg = text.slice(start, end).replace(/\s+/g, ' ')
    return seg
  }

  private async performSearch(): Promise<void> {
    const kw = this.keyword.trim()
    await this.ensureRdb()
    if (!this.rdb) {
      return
    }
    if (!kw) {
      this.results = []
      return
    }
    this.isLoading = true
    const like = this.escapeLike(kw)
    const sql = `SELECT w.id,w.title,w.author,w.content,d.name AS dynasty FROM works w LEFT JOIN datasets d ON (w.source_file = d.path OR w.source_file LIKE '%' || d.path || '%' OR d.path LIKE '%' || w.source_file || '%') WHERE w.title LIKE '%${like}%' ESCAPE '\\' OR w.author LIKE '%${like}%' ESCAPE '\\' OR w.content LIKE '%${like}%' ESCAPE '\\' LIMIT 50`
    try {
      const resultSet = await this.rdb.querySql(sql)
      const list: Array<SearchResultItem> = []
      try {
        while (resultSet.goToNextRow()) {
          const id = Number(resultSet.getLong(resultSet.getColumnIndex('id')))
          const title = resultSet.getString(resultSet.getColumnIndex('title'))
          const author = resultSet.getString(resultSet.getColumnIndex('author'))
          const dynasty = resultSet.getString(resultSet.getColumnIndex('dynasty'))
          const content = resultSet.getString(resultSet.getColumnIndex('content'))
          list.push({
            id,
            title,
            author,
            dynasty,
            snippet: this.buildSnippet(content, kw)
          })
        }
      } finally {
        resultSet.close()
      }
      this.results = list
    } catch (error) {
      const bizError = error as BusinessError
      console.error(`搜索失败, code=${bizError?.code}, message=${bizError?.message ?? error}`)
    } finally {
      this.isLoading = false
    }
  }

  private goBack(): void {
    router.back()
  }

  private clearKeyword(): void {
    this.keyword = ''
    this.results = []
  }

  private goToDetail(id: number): void {
    router.pushUrl({ url: 'pages/PoemDetail', params: { id: id.toString() } })
  }

  build() {
    Column() {
      Row() {
        Button('‹')
          .type(ButtonType.Normal)
          .fontColor(this.c('#e5f4f8', '#1f2937'))
          .backgroundColor('transparent')
          .onClick(() => { this.goBack() })

        Text('搜索诗词')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.c('#e5f4f8', '#1f2937'))
          .margin({ left: 8 })

        Blank()
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({ top: 16, bottom: 8, left: 16, right: 16 })

      Row() {
        TextInput({ placeholder: '搜索诗名、作者、诗句', text: this.keyword })
          .width('100%')
          .height(40)
          .fontSize(16)
          .placeholderColor(this.c('#5b6b73', '#9ca3af'))
          .fontColor(this.c('#e5f4f8', '#1f2937'))
          .backgroundColor(this.c('#1a2a30', '#e5e7eb'))
          .cancelButton({ style: CancelButtonStyle.INVISIBLE })
          .onChange((value: string) => { this.keyword = value })
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 8 })

      Button('搜索')
        .type(ButtonType.Capsule)
        .fontSize(16)
        .fontColor(this.c('#e5f4f8', '#ffffff'))
        .backgroundColor(this.c('#0a2a35', '#13b6ec'))
        .margin({ left: 16, right: 16 })
        .onClick(() => { this.performSearch() })

      if (this.isLoading) {
        Column() {
          LoadingProgress().width(32).height(32)
          Text('正在搜索...').fontSize(14).fontColor(this.c('#96a7af', '#6b7280')).margin({ top: 8 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .margin({ top: 24 })
      } else {
        List() {
          ForEach(this.results, (item: SearchResultItem) => {
            ListItem() {
              Column() {
                Text(item.title)
                  .fontSize(20)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.c('#e5f4f8', '#1f2937'))

                Text(item.dynasty ? `［${item.dynasty}］ ${item.author}` : item.author)
                  .fontSize(13)
                  .fontColor(this.c('#96a7af', '#6b7280'))
                  .margin({ top: 6 })

                if (item.snippet) {
                  Column() {
                    Text(item.snippet)
                      .fontSize(14)
                      .fontColor(this.c('#e5f4f8', '#4b5563'))
                      .margin({ top: 8 })
                  }
                }
              }
              .padding({ top: 14, bottom: 14, left: 16, right: 16 })
              .backgroundColor(this.c('#0d1a1f', '#ffffff'))
              .border({ width: 0.5, color: this.c('#0a2a35', '#e5e7eb') })
              .borderRadius(12)
              .margin({ top: 8, bottom: 8, left: 16, right: 16 })
              .onClick(() => { this.goToDetail(item.id) })
            }
          }, (item: SearchResultItem) => item.id.toString())
        }
      }

      
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.c(backgroundColor, '#f7f9fb'))
  }
}
