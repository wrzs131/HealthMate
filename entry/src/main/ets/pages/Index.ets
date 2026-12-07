import { AppColors } from '../common/constants/AppConstants';
import { RouteBridge } from '../common/RouteBridge';
import { AddDietPage } from './AddDietPage';
import { AboutPage } from './AboutPage';
import { AiChatPage } from './AiChatPage';
import { DietPage } from './DietPage';
import { GoalSettingPage } from './GoalSettingPage';
import { HomePage } from './HomePage';
import { MinePage } from './MinePage';
import { PrivacyPolicyPage } from './PrivacyPolicyPage';
import { SportPage } from './SportPage';
import { StartSportPage } from './StartSportPage';

/**
 * 应用根页面：Navigation（页面路由容器）+ Tabs（底部四 Tab）
 * M2 起子页面通过 pathStack.pushPathByName 进行路由跳转
 */
@Entry
@ComponentV2
struct Index {
  /** 当前选中 Tab 下标 */
  @Local currentIndex: number = 0;
  /** 全局路由栈，通过 @Provider 供子页面 @Consumer 使用 */
  @Provider('pathStack') pathStack: NavPathStack = new NavPathStack();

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
    .navDestination(this.pagesMap)
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .hideToolBar(true)
    .width('100%')
    .height('100%')
  }

  /**
   * 路由表：NavDestination 页面注册
   */
  @Builder
  private pagesMap(name: string) {
    if (name === 'StartSport') {
      StartSportPage()
    } else if (name === 'AddDiet') {
      AddDietPage()
    } else if (name === 'GoalSetting') {
      GoalSettingPage()
    } else if (name === 'AiChat') {
      AiChatPage()
    } else if (name === 'PrivacyPolicy') {
      PrivacyPolicyPage()
    } else if (name === 'About') {
      AboutPage()
    }
  }

  private tabsController: TabsController = new TabsController();

  aboutToAppear(): void {
    // 服务卡片拉起目标页（EntryAbility → RouteBridge → 此处路由）
    RouteBridge.register((target: string) => {
      this.pushRoute(target);
    });
  }

  aboutToDisappear(): void {
    RouteBridge.unregister();
  }

  private pushRoute(name: string): void {
    const routes: string[] = ['StartSport', 'AddDiet', 'GoalSetting', 'AiChat', 'PrivacyPolicy', 'About'];
    if (routes.indexOf(name) >= 0) {
      this.pathStack.pushPathByName(name, 'card');
    }
  }
}
