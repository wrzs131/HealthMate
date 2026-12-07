import { AppColors } from '../common/constants/AppConstants';
import { DietPage } from './DietPage';
import { HomePage } from './HomePage';
import { MinePage } from './MinePage';
import { SportPage } from './SportPage';

/**
 * 应用根页面：Navigation（页面路由容器）+ Tabs（底部四 Tab）
 * M2 起子页面通过 pathStack.pushPathByName 进行路由跳转
 */
@Entry
@ComponentV2
struct Index {
  /** 当前选中 Tab 下标 */
  @Local currentIndex: number = 0;
  /** 全局路由栈，供子页面跳转使用 */
  pathStack: NavPathStack = new NavPathStack();

  @Builder
  private tabBarBuilder(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(12)
        .fontWeight(index === this.currentIndex ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(index === this.currentIndex
          ? AppColors.PRIMARY
          : AppColors.TEXT_SECONDARY)
      // 选中态指示点
      Row()
        .width(4)
        .height(4)
        .borderRadius(2)
        .backgroundColor(index === this.currentIndex ? AppColors.PRIMARY : Color.Transparent)
        .margin({ top: 3 })
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height('100%')
  }

  build() {
    Navigation(this.pathStack) {
      Tabs({
        index: this.currentIndex,
        barPosition: BarPosition.End,
        controller: this.tabsController
      }) {
        TabContent() {
          HomePage()
        }
        .tabBar(this.tabBarBuilder('首页', 0))

        TabContent() {
          SportPage()
        }
        .tabBar(this.tabBarBuilder('运动', 1))

        TabContent() {
          DietPage()
        }
        .tabBar(this.tabBarBuilder('饮食', 2))

        TabContent() {
          MinePage()
        }
        .tabBar(this.tabBarBuilder('我的', 3))
      }
      .scrollable(false)
      .barHeight(56)
      .backgroundColor(AppColors.CARD_BG)
      .onChange((index: number) => {
        this.currentIndex = index;
      })
      .width('100%')
      .height('100%')
    }
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .hideToolBar(true)
    .width('100%')
    .height('100%')
  }

  private tabsController: TabsController = new TabsController();
}
