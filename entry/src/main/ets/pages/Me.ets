import { fileIo as fs } from '@kit.CoreFileKit'
import { relationalStore } from '@kit.ArkData'
import { BusinessError } from '@kit.BasicServicesKit'
import { common, ConfigurationConstant } from '@kit.AbilityKit'
import router from '@ohos.router'

const accentColor = '#13b6ec'
const backgroundColor = '#101d22'

let context = AppStorage.get('context') as UIContext
let UiAbilityContent = context.getHostContext() as common.UIAbilityContext
let RDBDirectory = UiAbilityContent.databaseDir
let resource = UiAbilityContent.resourceManager

const DB_NAME = 'poetry.db'

async function initDatabase(): Promise<void> {
  const targetDir = `${RDBDirectory}/rdb`
  const targetFile = targetDir + '/' + DB_NAME
  try { await fs.mkdir(targetDir, true) } catch (_e) {}
  try { const exists = await fs.access(targetDir + '/' + DB_NAME); if (exists) { return } } catch (_e) {}
  try {
    const raw = await resource.getRawFd(DB_NAME)
    const dest = fs.openSync(targetFile, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE)
    const size: number = 1024 * 1024
    let buf: ArrayBuffer = new ArrayBuffer(size)
    let read = 0
    while (read < raw.length) {
      const chunk = Math.min(size, raw.length - read)
      const len = fs.readSync(raw.fd, buf, { offset: raw.offset + read, length: chunk })
      if (len <= 0) { break }
      fs.writeSync(dest.fd, buf, { offset: read, length: len })
      read += len
    }
  } catch (_e) {}
}

async function getRDB(): Promise<relationalStore.RdbStore | undefined> {
  const cfg: relationalStore.StoreConfig = { name: DB_NAME, securityLevel: relationalStore.SecurityLevel.S1 }
  try { return await relationalStore.getRdbStore(UiAbilityContent, cfg) } catch (_e) { return undefined }
}

PersistentStorage.PersistProp('fontSizeScale', 1.0);

@Entry
@Component
struct MePage {
  @State nickname: string = '诗三百'
  @State favCount: number = 0
  @State darkMode: boolean = false
  @StorageLink('isDarkMode') isDarkMode: boolean = true
  @StorageLink('fontSizeScale') fontSizeScale: number = 1.0
  @State showAbout: boolean = false
  private rdb: relationalStore.RdbStore | undefined = undefined

  aboutToAppear(): void {
    // Ensure persistence is set up (best practice to do this in EntryAbility, but safe here if checked)
    if (AppStorage.Get('fontSizeScale') === undefined) {
      AppStorage.SetOrCreate('fontSizeScale', 1.0);
    }
    if (AppStorage.Get('isDarkMode') === undefined) {
      AppStorage.SetOrCreate('isDarkMode', false);
    }
    
    initDatabase().then(() => {
      getRDB().then((rdb) => {
        this.rdb = rdb
        this.loadFavCount()
      })
    })
  }

  private c(dark: string, light: string): string { return this.isDarkMode ? dark : light }
  private applyAppColorMode(): void {
    try {
      UiAbilityContent.getApplicationContext().setColorMode(this.isDarkMode ? ConfigurationConstant.ColorMode.COLOR_MODE_DARK : ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT)
    } catch (_e) {}
  }

  private async ensureRdb(): Promise<void> {
    if (!this.rdb) {
      const cfg: relationalStore.StoreConfig = { name: DB_NAME, securityLevel: relationalStore.SecurityLevel.S1 }
      try { this.rdb = await relationalStore.getRdbStore(UiAbilityContent, cfg) } catch (_e) {}
    }
    if (this.rdb) { try { await this.rdb.executeSql('CREATE TABLE IF NOT EXISTS favorites (work_id INTEGER PRIMARY KEY)') } catch (_e) {} }
  }

  private async loadFavCount(): Promise<void> {
    await this.ensureRdb()
    if (!this.rdb) { return }
    try {
      const rs = await this.rdb.querySql('SELECT COUNT(1) AS c FROM favorites')
      try { if (rs.goToNextRow()) { this.favCount = Number(rs.getLong(rs.getColumnIndex('c'))) } } finally { rs.close() }
    } catch (_e) {}
  }

  build() {
    Column() {
      // 内容区域
      Column() {
        // 收藏统计卡片
        Row() {
          Row() { Text('❤').fontSize(18).fontColor(accentColor) }
            .width(40).height(40).backgroundColor(this.c('#122a32','#e6eef3')).borderRadius(8).alignItems(VerticalAlign.Center).justifyContent(FlexAlign.Center)
          Column() {
            Text('收藏统计').fontSize(16).fontColor(this.c('#e5f4f8','#1f2937'))
          }
          .margin({ left: 12 })
          Blank()
          Text(`${this.favCount} 首`).fontSize(13).fontColor(this.c('#96a7af','#6b7280'))
          Text('›').fontSize(20).fontColor(this.c('#5b6b73','#6b7280')).margin({ left: 8 })
        }
        .padding({ left: 16, right: 16, top: 14, bottom: 14 })
        .backgroundColor(this.c('#0f1f24','#ffffff'))
        .borderRadius(12)
        .width('100%')
        .margin({ bottom: 12 })
        .onClick(() => { router.pushUrl({ url: 'pages/Favorites' }) })

        // 设置组卡片
        Column() {
          // 字体大小
          Row() {
            Row() { Text('TT').fontSize(16).fontColor(accentColor) }
              .width(40).height(40).backgroundColor(this.c('#122a32','#e6eef3')).borderRadius(8).alignItems(VerticalAlign.Center).justifyContent(FlexAlign.Center)
            Text('字体大小').fontSize(16).fontColor(this.c('#e5f4f8','#1f2937')).margin({ left: 12 })
            Blank()
            Row() {
              Text('小')
                .fontSize(12)
                .fontColor(this.fontSizeScale === 0.85 ? '#e5f4f8' : this.c('#96a7af','#6b7280'))
                .backgroundColor(this.fontSizeScale === 0.85 ? (this.isDarkMode ? '#334b5c' : '#334b5c') : 'transparent')
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(14)
                .onClick(() => { this.fontSizeScale = 0.85 })
              Text('标准')
                .fontSize(12)
                .fontColor(this.fontSizeScale === 1.0 ? '#e5f4f8' : this.c('#96a7af','#6b7280'))
                .backgroundColor(this.fontSizeScale === 1.0 ? (this.isDarkMode ? '#334b5c' : '#334b5c') : 'transparent')
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(14)
                .onClick(() => { this.fontSizeScale = 1.0 })
              Text('大')
                .fontSize(12)
                .fontColor(this.fontSizeScale === 1.15 ? '#e5f4f8' : this.c('#96a7af','#6b7280'))
                .backgroundColor(this.fontSizeScale === 1.15 ? (this.isDarkMode ? '#334b5c' : '#334b5c') : 'transparent')
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(14)
                .onClick(() => { this.fontSizeScale = 1.15 })
            }
            .backgroundColor(this.c('#122a32','#e6eef3'))
            .borderRadius(16)
            .padding(2)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Divider().color(this.c('#1a2a30','#e5e7eb')).strokeWidth(1).padding({ left: 68 })

          // 暗黑模式
          Row() {
            Row() { Text('☾').fontSize(16).fontColor(accentColor) }
              .width(40).height(40).backgroundColor(this.c('#122a32','#e6eef3')).borderRadius(8).alignItems(VerticalAlign.Center).justifyContent(FlexAlign.Center)
            Text('暗黑模式').fontSize(16).fontColor(this.c('#e5f4f8','#1f2937')).margin({ left: 12 })
            Blank()
            Toggle({ type: ToggleType.Switch, isOn: this.isDarkMode })
              .selectedColor(accentColor)
              .onChange((v: boolean) => { this.isDarkMode = v; this.applyAppColorMode(); })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Divider().color(this.c('#1a2a30','#e5e7eb')).strokeWidth(1).padding({ left: 68 })

          // 关于应用
          Row() {
            Row() { Text('i').fontSize(16).fontColor(accentColor) }
              .width(40).height(40).backgroundColor(this.c('#122a32','#e6eef3')).borderRadius(8).alignItems(VerticalAlign.Center).justifyContent(FlexAlign.Center)
            Text('关于应用').fontSize(16).fontColor(this.c('#e5f4f8','#1f2937')).margin({ left: 12 })
            Blank()
            Text('›').fontSize(20).fontColor('#5b6b73')
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })
          .onClick(() => { this.showAbout = true })

          if (this.showAbout) {
            Column() {
              Row() {
                Button('‹ 返回')
                  .type(ButtonType.Normal)
                  .fontSize(16)
                  .fontColor('#C46E54')
                  .backgroundColor('transparent')
                  .padding({ left: 8, right: 8 })
                  .onClick(() => { this.showAbout = false })
              }
              .width('100%')
              .justifyContent(FlexAlign.Start)

              Row() {
                Image($r('app.media.logo'))
                  .width(64)
                  .height(64)
                  .borderRadius(12)
                Column() {
                  Text('诗韵')
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.c('#e5f4f8','#1f2937'))
                  Text('每日精选古诗词，与你共赏风雅')
                    .fontSize(12)
                    .fontColor(this.c('#96a7af','#6b7280'))
                    .margin({ top: 6 })
                }
                .margin({ left: 12 })
              }
              .alignItems(VerticalAlign.Center)

              Column() {
                Text('版本：1.0.0')
                  .fontSize(12)
                  .fontColor(this.c('#96a7af','#6b7280'))
                Text('作者：张立俭')
                  .fontSize(12)
                  .fontColor(this.c('#96a7af','#6b7280'))
                  .margin({ top: 6 })
                Text('说明：本应用收录与展示古诗词，支持收藏与搜索。')
                  .fontSize(12)
                  .fontColor(this.c('#96a7af','#6b7280'))
                  .margin({ top: 6 })
              }
              .margin({ top: 16 })
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 10, bottom: 14 })
            .backgroundColor(this.c('#0f1f24','#ffffff'))
            .borderRadius(12)
          }
        }
        .backgroundColor(this.c('#0f1f24','#ffffff'))
        .borderRadius(12)
        .width('100%')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 24 })
      .layoutWeight(1)

      Row() {
        Column() { Text('📖').fontSize(22).fontColor('#cbd5e1'); Text('诗词').fontSize(12).fontColor('#cbd5e1') }
          .alignItems(HorizontalAlign.Center)
          .onClick(() => { router.replaceUrl({ url: 'pages/Index' }) })
        Column() { Text('🔖').fontSize(22).fontColor('#cbd5e1'); Text('收藏').fontSize(12).fontColor('#cbd5e1') }
          .alignItems(HorizontalAlign.Center)
          .onClick(() => { router.replaceUrl({ url: 'pages/Favorites' }) })
        Column() { Text('👤').fontSize(22).fontColor(accentColor); Text('我').fontSize(12).fontColor(accentColor) }
          .alignItems(HorizontalAlign.Center)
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
  }
}
