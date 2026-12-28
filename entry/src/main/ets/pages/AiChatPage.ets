import { AppColors } from '../common/constants/AppConstants';
import { AiChatMessage } from '../model/DataModels';
import { AiViewModel } from '../viewmodel/AiViewModel';

/**
 * AI 健康助手对话页（NavDestination 路由页）
 * - 有 Key：LLM 生成建议；无 Key：本地规则引擎降级（页面顶部可配置）
 */
@ComponentV2
export struct AiChatPage {
  @Local vm: AiViewModel = AiViewModel.getInstance();
  @Local inputText: string = '';
  /** 配置面板临时字段 */
  @Local apiKeyText: string = '';
  @Local apiUrlText: string = '';
  @Local modelText: string = '';
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    this.vm.init();
  }

  private async send(): Promise<void> {
    const text: string = this.inputText;
    this.inputText = '';
    await this.vm.send(text);
    // 等待列表布局完成后滚动到底部
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 120);
  }

  private showConfigPanel(): void {
    this.apiKeyText = this.vm.config.apiKey;
    this.apiUrlText = this.vm.config.apiUrl;
    this.modelText = this.vm.config.model;
    this.vm.showConfig = !this.vm.showConfig;
  }

  @Builder
  private messageBubble(row: RepeatItem<AiChatMessage>) {
    Row() {
      if (row.item.role === 'user') {
        Blank()
        Text(row.item.content)
          .fontSize(15)
          .fontColor(Color.White)
          .padding({ left: 14, right: 14, top: 10, bottom: 10 })
          .backgroundColor(AppColors.PRIMARY)
          .borderRadius(14)
          .constraintSize({ maxWidth: '76%' })
      } else {
        Text(row.item.content)
          .fontSize(15)
          .fontColor(AppColors.TEXT_PRIMARY)
          .lineHeight(22)
          .padding({ left: 14, right: 14, top: 10, bottom: 10 })
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(14)
          .constraintSize({ maxWidth: '80%' })
        Blank()
      }
    }
    .width('100%')
    .margin({ top: 8 })
  }

  build() {
    NavDestination() {
      Column() {
        // AI 服务配置面板（Key 为空时走规则引擎降级）
        if (this.vm.showConfig) {
          Column({ space: 8 }) {
            Text('LLM 服务配置（OpenAI 兼容协议）')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.TEXT_PRIMARY)
              .width('100%')
            TextInput({ text: this.apiKeyText, placeholder: 'API Key（留空则使用本地规则引擎）' })
              .height(42)
              .fontSize(13)
              .type(InputType.Password)
              .backgroundColor(AppColors.PAGE_BG)
              .borderRadius(10)
              .onChange((value: string) => {
                this.apiKeyText = value;
              })
            TextInput({ text: this.apiUrlText, placeholder: 'API 地址' })
              .height(42)
              .fontSize(13)
              .backgroundColor(AppColors.PAGE_BG)
              .borderRadius(10)
              .onChange((value: string) => {
                this.apiUrlText = value;
              })
            TextInput({ text: this.modelText, placeholder: '模型名称' })
              .height(42)
              .fontSize(13)
              .backgroundColor(AppColors.PAGE_BG)
              .borderRadius(10)
              .onChange((value: string) => {
                this.modelText = value;
              })
            Button('保存配置')
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor(AppColors.PRIMARY)
              .height(38)
              .width('100%')
              .borderRadius(19)
              .onClick(() => {
                this.vm.saveConfig(this.apiKeyText, this.apiUrlText, this.modelText);
              })
          }
          .padding(12)
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(14)
          .margin({ left: 16, right: 16, top: 8 })
        }

        // 消息列表
        List({ scroller: this.scroller, space: 0 }) {
          Repeat<AiChatMessage>(this.vm.messages)
            .each((row: RepeatItem<AiChatMessage>) => {
              ListItem() {
                this.messageBubble(row)
              }
            })
            .key((msg: AiChatMessage) => `${msg.id}`)
            .virtualScroll()
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 8 })
        .scrollBar(BarState.Off)

        // 发送中提示
        if (this.vm.sending) {
          Row({ space: 6 }) {
            LoadingProgress()
              .width(16)
              .height(16)
              .color(AppColors.PRIMARY)
            Text(this.vm.config.apiKey.length > 0 ? 'AI 正在思考…' : '本地规则引擎生成中…')
              .fontSize(12)
              .fontColor(AppColors.TEXT_SECONDARY)
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .padding(6)
        }

        // 输入区
        Row({ space: 10 }) {
          TextInput({ text: this.inputText, placeholder: '输入你的健康问题' })
            .layoutWeight(1)
            .height(44)
            .fontSize(15)
            .backgroundColor(AppColors.CARD_BG)
            .borderRadius(22)
            .onChange((value: string) => {
              this.inputText = value;
            })
            .onSubmit(() => {
              this.send();
            })
          Button(this.vm.sending ? '…' : '发送')
            .fontSize(15)
            .fontColor(Color.White)
            .backgroundColor(this.vm.sending ? AppColors.TEXT_SECONDARY : AppColors.PRIMARY)
            .height(44)
            .width(84)
            .borderRadius(22)
            .enabled(!this.vm.sending)
            .onClick(() => {
              this.send();
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 16 })
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppColors.PAGE_BG)
    }
    .title('AI 健康助手')
    .menus([
      {
        // AI 助手头像：点击展开/收起服务配置面板
        value: this.vm.config.apiKey.length > 0 ? '服务配置' : '接入 LLM',
        icon: $r('app.media.ai_avatar'),
        action: () => {
          this.showConfigPanel();
        }
      }
    ])
    .backgroundColor(AppColors.PAGE_BG)
  }
}
