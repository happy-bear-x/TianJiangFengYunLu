# =====================================================================
# ★ TJ_MainQuest — 主线任务指引（地图 HUD + 菜单任务页）
# ---------------------------------------------------------------------
# 背景：游戏没有地图，也没有成体系的主线提示（只有一本只覆盖前 30 步的
#       新手指南道具）。玩家不查攻略只能到处乱逛。
#
# 做法：不改原事件，纯读游戏自己的进度状态：
#   · 主线前半段：变量 1（主线）的取值 0..93；
#   · 被困五行阵：变量 26（0..11）；
#   · 主线后半段：开关 101..213（逐个接力的里程碑开关）；
#   · 番外篇章：阿诺线（诺城地图 + 开关 226..256）、天明线（百家村地图 +
#     变量 101）。
# 由本脚本把这些状态翻译成「章节 / 当前目标 / 目标地点 / 提示」：
#   1. 地图左上角常驻一条小提示（当前目标），点一下展开详情面板；
#   2. 菜单「系统 → 游戏帮助（任务页）」第一项动态显示当前主线详情，
#      该页底部有开关可控制地图上是否显示这条提示。
#
# 注入位置：Main 之前（依赖 Window_Base / Scene_Map / Game_Task /
#           TJTouch 已定义）。
# =====================================================================

module TJMainQuest
  # ---------------------------------------------------------------
  # 进度数据
  # ---------------------------------------------------------------
  # 前半段：变量 1 的每个取值 -> [章节, 当前目标, 目标地点, 提示]
  VAR1 = {}
  def self.add_var1(v, chapter, title, place, detail)
    VAR1[v] = [chapter, title, place, detail]
  end

  # 第一章 平安镇（0..13）
  add_var1 0, "第一章 平安镇", "去镇西找陈婆婆", "平安镇",
    "初到平安镇。往镇子西边（约 5,8 的西瓜摊）找陈婆婆，问问有没有需要帮忙的事。"
  add_var1 1, "第一章 平安镇", "去西瓜地找杨大爷", "平安镇-西瓜地",
    "陈婆婆托你去杨大爷家进西瓜。从平安镇南边出镇去西瓜地，进【西瓜地-民居】找杨大爷（14,8）。"
  add_var1 2, "第一章 平安镇", "去瓜地里看看脚印", "平安镇-西瓜地",
    "杨大爷说西瓜总被偷。到瓜地西南侧（约 6,17）查看，会发现可疑的脚印。"
  add_var1 3, "第一章 平安镇", "把脚印给杨大爷看", "平安镇-西瓜地",
    "回西瓜地-民居找杨大爷，把脚印给他看。他认出是野兽脚印，让你去兽林问周猎户。"
  add_var1 4, "第一章 平安镇", "去兽林猎户屋找周猎户", "平安镇-兽林",
    "出平安镇往郊外，经兽林到【猎户屋】找周猎户（6,6）。他眼睛不舒服，会托你采药。"
  add_var1 5, "第一章 平安镇", "再和周猎户说话", "平安镇-兽林（猎户屋）",
    "回到猎户屋再和周猎户（6,6）说一次话，他会把牛刀和野猪的线索给你，并指你去郊外山洞。"
  add_var1 6, "第一章 平安镇", "去郊外山洞消灭野猪", "平安镇-郊外→山洞",
    "从平安镇-郊外东侧的洞口（11,8）进入山洞，走到最里面（31,13）找到野猪并打败它。"
  add_var1 7, "第一章 平安镇", "回平安镇找陈婆婆", "平安镇",
    "野猪除掉了，回平安镇西瓜摊（5,8）找陈婆婆。走到摊前会遇到流氓欺负她，出手相助（战斗）。"
  add_var1 8, "第一章 平安镇", "帮柳紫仪一起对付流氓", "平安镇",
    "流氓又来欺负陈婆婆。到镇子西侧（约 3,18）看看，柳紫仪会出手，接着和她并肩打退流氓。"
  add_var1 9, "第一章 平安镇", "和恩人柳紫仪对话", "平安镇",
    "打退流氓后，和柳紫仪（3,18）说话，她会教你「风魔剑法」。"
  add_var1 10, "第一章 平安镇", "在镇上找恩人还玉佩", "平安镇-土地庙",
    "柳紫仪离开后，去（3,18）附近会发现她掉的玉佩。接着往镇子北侧（41,29）进【平安镇-土地庙】，会看到重伤的渡善。"
  add_var1 11, "第一章 平安镇", "去财主家取无根之水", "平安镇-财主家",
    "渡善要张财主家佛像下的「无根之水」续命。从平安镇（43,16）的门进【财主家】，在内室击败护卫（约 8,4 / 5,7 / 9,4），取得无根之水。"
  add_var1 12, "第一章 平安镇", "把水交给渡善", "平安镇-土地庙",
    "回土地庙找渡善（6,5），把无根之水交给他。他临终前把道德经和一封信托付给你，让你去无极派找无极道人。"
  add_var1 13, "第二章 四象八卦阵", "找人问无极派怎么走", "平安镇",
    "去平安镇东边（50,3）问衙役，他会告诉你：经过郊外的八卦阵就能到无极派。"
  add_var1 14, "第二章 四象八卦阵", "闯阵：接受「忠诚」考验", "平安镇-郊外→四象八卦阵",
    "在平安镇-郊外进入四象八卦阵。先到阵的西北角（3,2）接受「忠诚」的考验（战斗）。"
  add_var1 15, "第二章 四象八卦阵", "闯阵：接受「义胆」考验", "四象八卦阵",
    "到阵的东北角（35,2）接受「义胆」的考验（战斗）。"
  add_var1 16, "第二章 四象八卦阵", "闯阵：接受「勇气」考验", "四象八卦阵",
    "到阵的东南角（35,37）接受「勇气」的考验（战斗）。"
  add_var1 17, "第二章 四象八卦阵", "闯阵：接受「智慧」考验", "四象八卦阵",
    "到阵的西南角（3,37）接受「智慧」的考验。第二题「诗经源于哪个朝代？」答【汉朝】即可通过（答错要打一场）。"
  add_var1 18, "第三章 拜入无极派", "去天机阁见无极道人", "无极派-天机阁",
    "成功闯过四象八卦阵后，从阵中央（20,18）前往无极派，进【天机阁】找无极道人（12,5）。"
  add_var1 19, "第三章 拜入无极派", "和赵梦雪说话", "无极派-天机阁",
    "无极道人让赵梦雪照看你。在【天机阁】内（约 12,23）找赵梦雪说话，她会带你去后山砍柴。"
  add_var1 20, "第三章 拜入无极派", "和师姐一起去后山", "无极派-后山",
    "跟赵梦雪到【后山】。在后山（16,18）会遇到余师兄等人抓了一只狐狸，出手相救（战斗）。"
  add_var1 21, "第三章 拜入无极派", "问赵梦雪狐狸的事", "无极派-后山",
    "击退余师兄后，在后山（17,18）和赵梦雪说话。"
  add_var1 22, "第三章 拜入无极派", "再和赵梦雪说话", "无极派-后山",
    "再跟赵梦雪（17,18）对话，听她讲身世……剧情会直接跳到三个月后。"
  add_var1 23, "第三章 拜入无极派", "去找梦姐姐", "无极派-赵梦雪房间",
    "早上醒来，去【赵梦雪房间】（11,5）找她，一起下山行德。"
  add_var1 24, "第三章 拜入无极派", "去找掌门问问去哪", "无极派-天机阁",
    "赵梦雪让你去问掌门。到【天机阁】找无极道人（12,5），他说今天古村有余兴节，让你们去维持治安。"
  add_var1 25, "第四章 古村疑云", "前往古村维护治安", "古村",
    "从平安镇-郊外南侧（30,23）前往古村。进村后到【古村-客栈】（7,9）看看热闹。"
  add_var1 26, "第四章 古村疑云", "问问梦姐姐", "古村-客栈",
    "在客栈里（7,12）问赵梦雪，她会让你在这玩，自己出去巡视。"
  add_var1 27, "第四章 古村疑云", "去参加智力问答", "古村-客栈",
    "到客栈（7,9）找村长参加余兴节问答：①敦煌莫高窟 ②太行山 ③立春 ④宫殿的台阶。"
  add_var1 28, "第四章 古村疑云", "去找梦姐姐", "古村",
    "答完题去古村东侧（40,13）找赵梦雪，她说古嫂家出事了。"
  add_var1 29, "第四章 古村疑云", "去古嫂家看看", "古村-民居",
    "到【古嫂家（古村-民居）】（8,8）问古嫂，她说小志一早出去玩到现在没回来。"
  add_var1 30, "第四章 古村疑云", "去找小黑问问", "古村-民居",
    "古嫂说小志常和一个叫「小黑」的孩子玩。去旁边那间民居（17,4）找到躲着的小黑。"
  add_var1 31, "第四章 古村疑云", "去买冰糖葫芦哄小黑", "古村",
    "小黑不肯说。到古村（17,13）的小贩那里买冰糖葫芦，小贩却说卖完了。"
  add_var1 32, "第四章 古村疑云", "再找找哪还有冰糖葫芦", "古村",
    "到古村（23,12）的小孩那里，花 60 两买下最后一串冰糖葫芦。"
  add_var1 33, "第四章 古村疑云", "拿冰糖葫芦去找小黑", "古村-民居",
    "把冰糖葫芦给小黑（17,4），他会说出小志被一群兔子背去了古村外的森林。"
  add_var1 34, "第四章 古村疑云", "去古村外的森林找小志", "古村-森林",
    "从古村到【古村-森林】，在深处（34,2）打败兔子精，救下小志。"
  add_var1 35, "第四章 古村疑云", "上前看看小志", "古村-森林",
    "小志被吓晕了，上前看看他（34,1），然后把他送回古嫂家。"
  add_var1 36, "第四章 古村疑云", "把小志送回古嫂家", "古村-民居",
    "把昏迷的小志送回古嫂家（8,8），古嫂会送你一件盔甲。"
  add_var1 37, "第四章 古村疑云", "回去找赵梦雪", "古村",
    "回古村（27,13）告诉赵梦雪事情办妥了。"
  add_var1 38, "第四章 古村疑云", "回无极派禀告掌门", "无极派-天机阁",
    "到【天机阁】向无极道人（12,5）禀告兔子精的事。剧情会一晃十年过去。"
  add_var1 39, "第五章 无极比武大会", "找余师兄讨回经书", "无极派",
    "十年后。在【无极派】广场（25,26）遇到余师兄抢你的经书，出手抢回来（战斗），随后被引到后山。"
  add_var1 40, "第五章 无极比武大会", "在后山迎战老虎", "无极派-后山",
    "在后山（19,18）遇到老虎，打败它；然后从后山（28,24）的洞口进入山洞。"
  add_var1 41, "第五章 无极比武大会", "在后山迎战老虎", "无极派-后山",
    "在后山（19,18）遇到老虎，打败它；然后从后山（28,24）的洞口进入山洞。"
  add_var1 42, "第五章 无极比武大会", "探索山洞，应对怪兽", "后山山洞",
    "进洞走到深处（4,36）会遇到怪兽（剧情战）。道德经夹层里藏着《苍龙剑诀》。"
  add_var1 43, "第五章 无极比武大会", "回天机阁找无极道人", "无极派-天机阁",
    "回【天机阁】见无极道人（12,5）。他会宣布明天举行比武大会。"
  add_var1 44, "第五章 无极比武大会", "回房休息到第二天", "无极派-男弟子房",
    "回【男弟子房】，到（7,7 或 8,7）的床铺休息，进入第二天。"
  add_var1 45, "第五章 无极比武大会", "再休息到比武当天", "无极派-男弟子房",
    "再找一张床（9,12 / 10,12 / 11,12）休息，第二天比武大会开始。"
  add_var1 46, "第五章 无极比武大会", "去比武大会开场", "无极派",
    "到太极广场（24,31）听无极道人宣布比武规则。"
  add_var1 47, "第五章 无极比武大会", "找月影大师抽签", "无极派",
    "到（23,30）找月影大师抽签。"
  add_var1 48, "第五章 无极比武大会", "和赵梦雪聊聊抽签结果", "无极派",
    "到（27,38）找赵梦雪说话，过场后到第二天。"
  add_var1 49, "第五章 无极比武大会", "再找月影大师问对阵", "无极派",
    "到（23,30）找月影大师，安排你对阵余乘风。"
  add_var1 50, "第五章 无极比武大会", "去比武台对战余乘风", "无极派",
    "到比武台（27,28）和余乘风比武（战斗）。"
  add_var1 51, "第五章 无极比武大会", "找月影大师问下一场", "无极派",
    "到（23,30）找月影大师，下一场决赛对赵梦雪。"
  add_var1 52, "第五章 无极比武大会", "去比武台对战赵梦雪", "无极派",
    "到比武台（27,38）和赵梦雪比武（剧情）。"
  add_var1 53, "第五章 无极比武大会", "听道伊到场后说什么", "无极派",
    "比武后道伊出来质问（23,32）……到那里继续对话。"
  add_var1 54, "第五章 无极比武大会", "继续和道伊对话", "无极派",
    "在（23,32）与道伊对话。"
  add_var1 55, "第五章 无极比武大会", "看无极道人如何处理", "无极派",
    "到（24,31）无极道人身旁，看掌门如何喝止道伊。"
  add_var1 56, "第五章 无极比武大会", "听无极道人宣布大会结果", "无极派",
    "无极道人宣布比武大会结束，前三名可进三神宝塔。"
  add_var1 57, "第五章 无极比武大会", "找赵梦雪一起去三神塔", "无极派",
    "到（27,38）和赵梦雪对话，她会加入队伍。"
  add_var1 58, "第五章 无极比武大会", "进入三神塔一层", "三神塔-一层",
    "到无极派（51,29 或 52,29）的门进【三神塔】，在（34,6）接受风火长老的考验（战斗）。"
  add_var1 59, "第五章 无极比武大会", "再和风火长老对话", "三神塔-一层",
    "和风火长老（34,6）说话，领取奖励。"
  add_var1 60, "第五章 无极比武大会", "上三神塔二层", "三神塔-二层",
    "上二层，到（6,6）接受雷鸣长老的考验（战斗）。"
  add_var1 61, "第五章 无极比武大会", "再和雷鸣长老对话", "三神塔-二层",
    "和雷鸣长老（6,6）说话，领取宝衣。"
  add_var1 62, "第五章 无极比武大会", "上三神塔三层", "三神塔-三层",
    "上三层，到（19,6）接受闪电长老的三招考验（战斗）。"
  add_var1 63, "第五章 无极比武大会", "再和闪电长老对话", "三神塔-三层",
    "和闪电长老（19,6）说话，他会传授你心法。"
  add_var1 64, "第五章 无极比武大会", "再找闪电长老送你下山", "三神塔-三层",
    "再和闪电长老（19,6）说话，他会把你送回无极派。"
  add_var1 65, "第五章 无极比武大会", "回天机阁见无极道人", "无极派-天机阁",
    "回【天机阁】找无极道人（12,6）。他说凤阳村常有小孩失踪，派你和赵梦雪去调查。"
  add_var1 66, "第六章 凤阳村", "坐船去凤阳村", "凤阳村",
    "到平安镇-郊外码头（5,5）找船夫，付 50 两坐船到洛阳-郊外；再往西走到（0,27）进入【凤阳村】。进村后去【凤阳-客栈】（7,10）找老板买包子。"
  add_var1 67, "第六章 凤阳村", "去客栈看看情况", "凤阳-客栈",
    "到客栈里侧（4,11）看看柳紫仪如何教训闹事的逍遥谷弟子。"
  add_var1 68, "第六章 凤阳村", "到客栈（17,10）那边看看", "凤阳-客栈",
    "往客栈（17,10）方向走，逍遥谷掌门要向柳紫仪放暗器，陆孤梵会替她挡下。"
  add_var1 69, "第六章 凤阳村", "与柳紫仪并肩迎战", "凤阳-客栈",
    "在（17,10）触发战斗，和柳紫仪一起击退逍遥谷掌门。"
  add_var1 70, "第六章 凤阳村", "和柳紫仪说话", "凤阳-客栈",
    "回到（17,10）继续剧情对话。"
  add_var1 71, "第六章 凤阳村", "斥责逍遥谷掌门", "凤阳-客栈",
    "在（17,10）继续对话，把逍遥谷掌门骂走。"
  add_var1 72, "第六章 凤阳村", "找客栈老板领谢礼", "凤阳-客栈",
    "到客栈（7,10）找老板，他会送你包子。"
  add_var1 73, "第六章 凤阳村", "找柳紫仪说话", "凤阳-客栈",
    "去客栈里侧（4,11）找柳紫仪说话，会听到有人喊救命。"
  add_var1 74, "第六章 凤阳村", "去凤阳村（9,6）救人", "凤阳村",
    "到凤阳村（9,6）救被捉的小孩，蒙面人现身（战斗）。"
  add_var1 75, "第七章 蒙面人之谜", "追问蒙面人", "凤阳村",
    "在（9,6）继续追问蒙面人小孩的下落。"
  add_var1 76, "第七章 蒙面人之谜", "去看看追来的柳紫仪", "凤阳村",
    "柳紫仪追到凤阳村（9,15），过去和她说话。"
  add_var1 77, "第七章 蒙面人之谜", "与柳紫仪交手", "凤阳村",
    "在（9,15）和柳紫仪交手（战斗），蒙面人趁机逃走。"
  add_var1 78, "第七章 蒙面人之谜", "向柳紫仪解释玉佩", "凤阳村",
    "在（9,15）向柳紫仪解释玉佩的来历。"
  add_var1 79, "第七章 蒙面人之谜", "去村里打听蒙面人下落", "凤阳村",
    "到凤阳村（21,29）找赵梦雪商量，再到村里找人问问。"
  add_var1 80, "第七章 蒙面人之谜", "找小强问线索", "凤阳村",
    "到凤阳村（39,20）找小强，他想要一个泥偶人才肯说。"
  add_var1 81, "第七章 蒙面人之谜", "去凤阳-民居找泥人张", "凤阳-民居",
    "到【凤阳-民居】（12,4）找泥人张。他中了土地妖的咒，捏不了泥人。"
  add_var1 82, "第七章 蒙面人之谜", "去大禹山山洞对付土地妖", "大禹山-山洞",
    "从凤阳村西边（0,47）去大禹山，进【大禹山-山洞】找到土地妖（6,2），打败它拿到土地符（战斗）。"
  add_var1 83, "第七章 蒙面人之谜", "回泥人张处取泥偶人", "凤阳-民居",
    "带土地符回【凤阳-民居】（12,4）找泥人张，他会捏好泥偶人送给你。"
  add_var1 84, "第七章 蒙面人之谜", "把泥偶人交给小强", "凤阳村",
    "到凤阳村（39,20）把泥偶人交给小强。他说看到蒙面人走出了村子，往洛阳方向去了。"
  add_var1 85, "第八章 洛阳城", "去洛阳郊外追蒙面人", "洛阳-郊外",
    "从凤阳村东口（45,28）到【洛阳-郊外】，往西北走到（2,2）会遇到蒙面人一伙阻截。"
  add_var1 86, "第八章 洛阳城", "与柳紫仪并肩作战", "洛阳-郊外",
    "在洛阳-郊外（5,7）与柳紫仪一起打退蒙面人（战斗）。"
  add_var1 87, "第八章 洛阳城", "和柳紫仪对话", "洛阳-郊外",
    "在（5,7）和柳紫仪说话。"
  add_var1 88, "第八章 洛阳城", "和赵梦雪谈谈", "洛阳-郊外",
    "到（3,3）找赵梦雪，商量要不要带柳紫仪同行。"
  add_var1 89, "第八章 洛阳城", "再和柳紫仪对话", "洛阳-郊外",
    "回（5,7）和柳紫仪说话，互通姓名。"
  add_var1 90, "第八章 洛阳城", "再找赵梦雪说话", "洛阳-郊外",
    "到（3,3）和赵梦雪说话，她会赌气离队。"
  add_var1 91, "第八章 洛阳城", "和柳紫仪商量追上蒙面人", "洛阳-郊外",
    "回（5,7）和柳紫仪说话，然后一起去洛阳城。"
  add_var1 92, "第八章 洛阳城", "去洛阳城听柳紫仪分析", "洛阳城",
    "从洛阳-郊外（2,0）进入【洛阳城】，到城内（7,29 或 8,29）听柳紫仪分析，蒙面人往城东去了。"
  add_var1 93, "第八章 洛阳城", "去城东追蒙面人", "洛阳城东→山洞迷宫",
    "从洛阳城东门出去到【洛阳城东】，往入口（43,1）走进【山洞迷宫】，在（17,3）会遇到蒙面人。"
  # ---------------------------------------------------------------
  # 后半段（开关 101..213）：按剧情顺序排列。
  # 条件数组：正数 = 该开关必须为 ON；负数 = 该开关必须为 OFF。
  # 解析时取“最后一个满足条件的条目”，所以顺序即进度顺序。
  # ---------------------------------------------------------------
  SW = []
  def self.add_sw(cond, chapter, title, place, detail)
    SW << [[cond].flatten, chapter, title, place, detail]
  end

  # 第九章 洛邑风云（101..116）
  add_sw [101], "第九章 洛邑风云", "前往洛邑找道伊", "洛邑",
    "从洛阳城东的西南出口（0~2,23）前往【洛邑】，在城中（35,22）找到道伊师叔。"
  add_sw [102], "第九章 洛邑风云", "去洛邑-民居查看", "洛邑-民居",
    "道伊说黑衣人往民居方向跑了。进【洛邑-民居】（入口在洛邑 17,3），到（12,12）查看。"
  add_sw [103], "第九章 洛邑风云", "与道伊对话", "洛邑-民居",
    "在洛邑-民居（12,13）和道伊说话，他会诬陷你勾结魔教。"
  add_sw [104], "第九章 洛邑风云", "去问柳紫仪", "洛邑-民居",
    "到洛邑-民居（14,6）找柳紫仪，问清她的身份。"
  add_sw [105], "第九章 洛邑风云", "回道伊身边表态", "洛邑-民居",
    "道伊要你杀了柳紫仪证明清白。到洛邑-民居（12,8）面对道伊（战斗）。"
  add_sw [106], "第九章 洛邑风云", "等道玄赶到", "洛邑-民居",
    "到洛邑-民居（11,12）等无极道人和道玄赶来。"
  add_sw [107], "第九章 洛邑风云", "与道玄对话", "洛邑-民居",
    "在（11,12）继续对话，无极道人会把你们带回无极派。"
  add_sw [108], "第九章 洛邑风云", "回天机阁见无极道人", "无极派-天机阁",
    "回【天机阁】找无极道人（12,6），他会问起赵梦雪的下落。"
  add_sw [109], "第九章 洛邑风云", "去天机阁门口看看", "无极派-天机阁",
    "到【天机阁】南侧门口（12,18）看道童通报——逍遥派掌门求见。"
  add_sw [110], "第九章 洛邑风云", "听逍遥子问罪", "无极派-天机阁",
    "到【天机阁】（11,18）听逍遥子兴师问罪。"
  add_sw [111], "第九章 洛邑风云", "听无极道人发落", "无极派-天机阁",
    "回【天机阁】（12,6）找无极道人，他让你先回房。"
  add_sw [112], "第九章 洛邑风云", "回男弟子房休息", "无极派-男弟子房",
    "回【男弟子房】到床铺（7,7 或 8,7）休息。半夜有人潜入藏经阁。"
  add_sw [113], "第九章 洛邑风云", "去藏经阁查看", "无极派-藏经阁",
    "从无极派进入【藏经阁】（6,7 或 7,7）查看，黑衣人不见了。"
  add_sw [114], "第九章 洛邑风云", "向无极道人解释", "无极派-藏经阁",
    "到藏经阁里侧（6,12）向无极道人解释，道伊会借机废你武功。"
  add_sw [115], "第九章 洛邑风云", "听柳紫仪报信", "无极派-藏经阁",
    "柳紫仪出现在藏经阁（8,13），她说黑衣人就是道伊，让你快去后山。"
  add_sw [116], "第九章 洛邑风云", "离开藏经阁去后山", "无极派",
    "从藏经阁出来，经无极派去【后山】（离开时经过 27,16，道伊会追来）。"
  add_sw [141], "第九章 洛邑风云", "击退追来的道伊", "无极派",
    "道伊追到无极派（27,13），先击退他（战斗），然后再去后山。"
  add_sw [117], "第十章 苍龙剑诀", "在后山听柳紫仪说出真相", "无极派-后山",
    "到【后山】（16,11 或 17,11）和柳紫仪对话，得知黑衣人是道伊。"
  add_sw [118], "第十章 苍龙剑诀", "去朱雀洞", "朱雀洞",
    "听完真相后，从后山（16,10）的洞口进【朱雀洞】，到（17,2）打败朱雀，领悟剑诀。"
  add_sw [119], "第十章 苍龙剑诀", "去青龙洞", "青龙洞",
    "从朱雀洞深处（39,4）的出口进入【青龙洞】，在（3,14 附近）打败青龙。"
  add_sw [120], "第十章 苍龙剑诀", "去夜叉洞", "夜叉洞",
    "从青龙洞深处（39,2）进入【夜叉洞】，在（18,9）打败夜叉。"
  add_sw [121], "第十章 苍龙剑诀", "去霸王洞", "霸王洞",
    "从夜叉洞深处（39,15）进入【霸王洞】，在（17,17）打败霸王。"
  add_sw [122], "第十章 苍龙剑诀", "去战神洞", "战神洞",
    "从霸王洞深处（41,39）进入【战神洞】，在（13,26 或 13,27）打败战神。"
  add_sw [123], "第十章 苍龙剑诀", "和柳紫仪对话", "战神洞",
    "在战神洞（12,26）和柳紫仪对话。"
  add_sw [124], "第十章 苍龙剑诀", "离开禁地", "镐京野外",
    "从战神洞深处（29,29 或 28,29）走出禁地，到【镐京野外】。"
  add_sw [125], "第十一章 镐京·魔教", "进镐京找万事通", "镐京",
    "进入【镐京】，到城中（16,43）找万事通打听「像蝙蝠的人」：还价 900 两，不还价 1000 两。"
  add_sw [126], "第十一章 镐京·魔教", "去镐京-西野外", "镐京-西野外",
    "从镐京西门（0,14）出城到【镐京-西野外】，到（16,15）会看到重伤的月影大师。"
  add_sw [127], "第十一章 镐京·魔教", "去见道玄和道伊", "镐京-西野外",
    "月影大师把指环托付给你后，到西野外（15,22）见赶来的道玄和道伊。"
  add_sw [128], "第十一章 镐京·魔教", "面对道玄的质问", "镐京-西野外",
    "在（15,22）继续对话，道玄认定你勾结妖女谋害师父。"
  add_sw [129], "第十一章 镐京·魔教", "迎战道伊", "镐京-西野外",
    "道伊在（16,22）动手，打败他（战斗）。柳紫仪会冲上来替你挡招。"
  add_sw [131], "第十一章 镐京·魔教", "去看替你挡招的柳紫仪", "镐京-西野外",
    "到西野外（17,16）看看受伤的柳紫仪。"
  add_sw [130], "第十一章 镐京·魔教", "看鬼王现身", "镐京-西野外",
    "到西野外（6,14）附近，鬼王会出现，把你们带走。"
  add_sw [132], "第十一章 镐京·魔教", "在魔教房间问柳紫仪", "魔教-房间",
    "你被带到魔教【房间】（14,4）。和柳紫仪对话，问清现在的处境。"
  add_sw [133], "第十一章 镐京·魔教", "去找鬼王打听赵梦雪", "魔教",
    "到【魔教】大厅前（27,13）找鬼王和鬼幞，得知赵梦雪被关在地牢。"
  add_sw [134], "第十一章 镐京·魔教", "救赵梦雪：闯魔教地牢", "魔教-地牢",
    "从魔教（27,3 或 28,3）的地牢入口进【魔教-地牢】，在（42,22 / 43,22）击退看守。"
  add_sw [135], "第十一章 镐京·魔教", "进牢房找到赵梦雪", "地牢房间",
    "到地牢深处的【地牢房间】（12,4）找到赵梦雪，和她说上话。"
  add_sw [136], "第十一章 镐京·魔教", "打开牢门机关", "地牢房间",
    "如果还没开牢门，先到地牢房间（4,12）打开机关。"
  add_sw [137], "第十一章 镐京·魔教", "带赵梦雪逃出地牢", "魔教-半山腰",
    "从地牢逃到【魔教-半山腰】，在（23,8）追上赵梦雪。"
  add_sw [138], "第十一章 镐京·魔教", "和赵梦雪长谈", "魔教-半山腰",
    "在魔教-半山腰（23,7）和赵梦雪说话，把月影大师的指环交给她。"
  add_sw [139], "第十一章 镐京·魔教", "去鬼王房间带走柳紫仪", "鬼王房间",
    "到魔教的【鬼王房间】（11,4 或 12,4）带走柳紫仪。"
  add_sw [140], "第十一章 镐京·魔教", "前往蝙蝠洞", "蝙蝠洞",
    "从【蝙蝠山】进入【蝙蝠洞】，走到深处（34,31 或 35,31）打败蝙蝠王。"
  add_sw [142], "第十一章 镐京·魔教", "和赵梦雪对话", "蝙蝠洞",
    "在蝙蝠洞（35,32）和赵梦雪说话。"
  add_sw [143], "第十一章 镐京·魔教", "寻找被关的妖怪", "蝙蝠洞",
    "在蝙蝠洞（22,24）找到被关的狐狸精。"
  add_sw [144], "第十二章 南疆·回魂权杖", "前往南疆神龙谷", "神龙谷",
    "去南疆的【神龙谷】（33,10 附近）见神龙，取得盘古神杖。"
  add_sw [147], "第十二章 南疆·回魂权杖", "进南疆找客栈老板", "南疆-客栈",
    "到【南疆-客栈】（7,9）找老板打听回魂祭司。"
  add_sw [145], "第十二章 南疆·回魂权杖", "找假回魂祭司", "南疆",
    "到南疆集市（25,25）看看那个卖药的回魂祭司。"
  add_sw [146], "第十二章 南疆·回魂权杖", "跟踪祭司", "南疆",
    "到南疆东北角（41,5）当面质问祭司，拆穿这个骗子。"
  add_sw [148], "第十二章 南疆·回魂权杖", "找小孩失踪线索", "南疆-民居",
    "到【南疆-民居】（6,7）找王嫂问小孩失踪的事。"
  add_sw [149], "第十二章 南疆·回魂权杖", "去远古森林找线索", "万骷洞",
    "从南疆进入【远古森林】→【万骷洞】，在（22,22）打败九头怪鸟。"
  add_sw [150], "第十二章 南疆·回魂权杖", "寻找回魂大祭司", "万骷洞",
    "到万骷洞里（2,40）找到被困的回魂大祭司。"
  add_sw [151], "第十二章 南疆·回魂权杖", "万骷洞：触发「金」五行", "万骷洞",
    "到万骷洞（25,8）触发「金」五行机关。"
  add_sw [152], "第十二章 南疆·回魂权杖", "万骷洞：触发「木」五行", "万骷洞",
    "到万骷洞（4,26）触发「木」五行机关。"
  add_sw [153], "第十二章 南疆·回魂权杖", "万骷洞：触发「土」五行", "万骷洞",
    "到万骷洞（14,51）触发「土」五行机关。"
  add_sw [154], "第十二章 南疆·回魂权杖", "万骷洞：触发「水」五行", "万骷洞",
    "到万骷洞（38,32）触发「水」五行机关。"
  add_sw [155], "第十二章 南疆·回魂权杖", "万骷洞：触发「火」五行", "万骷洞",
    "到万骷洞（19,49）触发「火」五行机关，石门会打开。"
  add_sw [156], "第十二章 南疆·回魂权杖", "进水上乐园开机关", "水上乐园",
    "进【水上乐园】，到（8,9）触发开门机关。"
  add_sw [157], "第十二章 南疆·回魂权杖", "击败石像怪", "水上乐园",
    "在水上乐园（8,12）击败石像怪。"
  add_sw [158], "第十二章 南疆·回魂权杖", "过桥进兽姬室打蛇妖", "兽姬室",
    "过桥进入【兽姬室】，在（9,4）打败蛇妖，取回回魂权杖。"
  add_sw [159], "第十二章 南疆·回魂权杖", "找回魂大祭司救人", "水上乐园",
    "回【水上乐园】（20,9）找回魂大祭司，让他救柳紫仪。"
  add_sw [160], "第十二章 南疆·回魂权杖", "和水上乐园的柳紫仪说话", "水上乐园",
    "在水上乐园（19,9）和醒来的柳紫仪说话。"
  add_sw [161], "第十二章 南疆·回魂权杖", "再和回魂大祭司对话", "水上乐园",
    "到（20,9）再和回魂大祭司说话，他会传授你《生命夺取》。"
  add_sw [162], "第十二章 南疆·回魂权杖", "再和柳紫仪对话", "水上乐园",
    "到（19,9）再和柳紫仪说话，会听到小孩的哭声。"
  add_sw [163], "第十二章 南疆·回魂权杖", "循哭声找孩子们", "水上乐园",
    "去水上乐园（31,14）找到被拐的孩子们，把他们都送回家。"
  add_sw [164], "第十三章 沛城比武", "回洛邑找赵梦雪", "洛邑",
    "回【洛邑】找赵梦雪（30,23），问问孩子们送得怎么样了。"
  add_sw [165], "第十三章 沛城比武", "问柳紫仪送孩子的情况", "洛邑",
    "到洛邑（32,23）问柳紫仪，得知有个孩子的父亲去参加武林盟主大会了。"
  add_sw [166], "第十三章 沛城比武", "找人问武林大会", "洛邑",
    "到洛邑东南（41,36）问刀客，武林盟主大会在【沛城】举行。"
  add_sw [168], "第十三章 沛城比武", "前往沛城，找道伊", "沛城",
    "从洛邑往南到【沛城】，到城中（7,14 / 8,14 / 9,15 / 9,16 任一处）找道伊问比武大会。"
  add_sw [169], "第十三章 沛城比武", "找易容师易容", "沛城-民居",
    "到【沛城-民居】（10,5）找易容师。他要 15 个花胶——去【沛城郊外】打食人花（约 30% 概率掉落）凑够后回来。"
  add_sw [171], "第十三章 沛城比武", "和易容后的赵梦雪对话", "沛城-民居",
    "易容后，在沛城-民居（9,8）和赵梦雪说话。"
  add_sw [172], "第十三章 沛城比武", "和易容后的柳紫仪对话", "沛城-民居",
    "在沛城-民居（11,8）和柳紫仪说话。"
  add_sw [173], "第十三章 沛城比武", "去比武台找道伊", "沛城",
    "到沛城比武台（2,15）找道伊报名，对阵擂主秦霸。"
  add_sw [174], "第十三章 沛城比武", "去比武台对战秦霸", "沛城",
    "到比武台（17,18）和秦霸比武（战斗）。"
  add_sw [177], "第十三章 沛城比武", "和赵梦雪、柳紫仪商量赴宴", "沛城",
    "道伊邀你去沛城-客栈赴宴。先到沛城（7,15）和赵梦雪、（7,16）和柳紫仪说话，然后去【沛城-客栈】。"
  add_sw [178], "第十三章 沛城比武", "去沛城-客栈赴宴", "沛城-客栈",
    "到【沛城-客栈】（11,11）赴道伊的宴。"
  add_sw [180], "第十三章 沛城比武", "救出无极道人", "地下室",
    "从【沛城-秘密民居】进入【地下室】（11,5），救出被困的无极道人。"
  add_sw [181], "第十三章 沛城比武", "回比武场附近打听消息", "沛城",
    "赶回沛城比武场附近（17,7 或 16,7、18,7）找江湖好汉，得知道伊已当上盟主、魔教生变。"
  add_sw [183], "第十四章 魔教惊变", "回魔教", "魔教",
    "到沛城驿站找马夫（56,13），让他送你们去【魔教】。"
  add_sw [184], "第十四章 魔教惊变", "到魔教大厅", "魔教大厅",
    "进【魔教大厅】，到（12,4）见鬼王和柳紫仪。"
  add_sw [185], "第十四章 魔教惊变", "回房间和柳紫仪谈谈", "魔教-房间",
    "跟柳紫仪回魔教【房间】（11,7）。她觉得爹爹有些不对劲。"
  add_sw [186], "第十四章 魔教惊变", "夜探鬼心阁", "鬼心阁",
    "去魔教西侧的【鬼心阁】（魔教 10,13 入口），在阁内（8,13）触发机关。"
  add_sw [188, -186], "第十四章 魔教惊变", "从密道进密室", "鬼心阁",
    "机关打开后，到鬼心阁（4,5）的密道口进入密室。"
  add_sw [189], "第十四章 魔教惊变", "与鬼幞对质", "密室二",
    "在【密室二】（17,12）听鬼王揭穿鬼幞，然后到（17,14）现身与鬼幞对质。"
  add_sw [190], "第十四章 魔教惊变", "救下鬼王", "密室二",
    "在密室二（17,17）和鬼王对话。"
  add_sw [191], "第十四章 魔教惊变", "救无极道人：击败妖怪", "密室",
    "进【密室】深处（33,6 附近）击败妖怪，救出无极道人。"
  add_sw [193], "第十四章 魔教惊变", "听无极道人交代", "密室",
    "在密室（29,7）和无极道人对话，他让你去少林寺报信。"
  add_sw [194], "第十四章 魔教惊变", "前往少林，先过少寺村", "少寺村",
    "到少林脚下的【少寺村】，在（29,10）击退强盗。"
  add_sw [197], "第十五章 少林·万王洞", "到达少林寺", "少林寺",
    "进【少林寺】，到（21,5）找方丈渡海。"
  add_sw [198], "第十五章 少林·万王洞", "收拾鬼幞和道伊", "少林寺",
    "在少林寺内（20,7 或 22,7）击败道伊与鬼幞（战斗）。"
  add_sw [200], "第十五章 少林·万王洞", "追问逃跑的道伊鬼幞", "少林寺",
    "在少林寺（20,7 或 22,7）继续对话，得知他们从后山挖洞逃往万王洞。"
  add_sw [201], "第十五章 少林·万王洞", "追至万王洞", "少林十八弯",
    "从少林寺后山进入【少林十八弯】，在（2,11~14）找到洞口追进去。"
  add_sw [203], "第十五章 少林·万王洞", "万王洞一层击败鬼幞", "万王洞一层",
    "在【万王洞一层】（31,3）击败鬼幞。"
  add_sw [204], "第十五章 少林·万王洞", "万王洞二层面对道伊", "万王洞二层",
    "下到【万王洞二层】，在（5,26）找到道伊。"
  add_sw [206], "第十五章 少林·万王洞", "万王洞三层决战兽神", "万王洞三层",
    "下到【万王洞三层】，在（10,13）与兽神决战。"
  add_sw [208], "第十五章 少林·万王洞", "面对变身的赵梦雪", "万王洞三层",
    "到万王洞三层（10,11）继续剧情——赵梦雪竟是兽神的「神女」。"
  add_sw [209], "第十五章 少林·万王洞", "与兽神决战", "万王洞三层",
    "战斗结束后，到（11,16）与赵梦雪告别。"
  add_sw [211], "第十五章 少林·万王洞", "回无极派天机阁", "无极派-天机阁",
    "被送回无极派后，到【天机阁】（12,7）见无极道人，交代后事。"
  add_sw [213], "主线完结", "主线已完结，自由探索", "任意",
    "主线剧情已经全部通关。可以继续完成支线、收集套装或四处探索。"
  # ---------------------------------------------------------------
  # 番外：阿诺线（诺城，开关 226..256）——[条件, 当前目标, 目标地点, 提示]
  # ---------------------------------------------------------------
  NO_MAPS = [105, 113, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183].freeze
  NO = [
    [[226], "去客厅听妈妈唠叨", "阿诺家", "妈妈在客厅（12,7）叫你起床，过去和她说话。"],
    [[227], "帮妈妈捉 3 只老鼠", "阿诺家", "屋里藏着 3 只老鼠，把它们都捉住，再回去找妈妈（12,7）。"],
    [[228], "去学校上课", "诺城-教室", "从家里出来去学校，进教室（9,13 或 10,13）喊「报告」。"],
    [[229], "和老师对话", "诺城-教室", "在教室里和老师说话，领到打扫操场的任务。"],
    [[230], "打扫操场：第 1 个垃圾桶", "诺城-篮球场", "到学校【篮球场】（14,18 附近）打扫第 1 个垃圾桶。"],
    [[231], "打扫操场：第 2 个垃圾桶", "诺城-篮球场", "在篮球场找到第 2 个垃圾桶并打扫。"],
    [[232], "打扫操场：第 3 个垃圾桶", "诺城-篮球场", "在篮球场找到第 3 个垃圾桶并打扫。"],
    [[233], "打扫操场：第 4 个垃圾桶", "诺城-篮球场", "在篮球场找到第 4 个垃圾桶并打扫（会误吞蟑螂）。"],
    [[234], "去医务室拿打虫药", "诺城-医务室", "到【医务室】（3,3）找医师拿药。"],
    [[235], "回操场灭蟑螂", "诺城-篮球场", "回【篮球场】（16,17 附近）按提示「吃药」。"],
    [[236], "和会说话的老鼠对话", "诺城-篮球场", "在操场（9,9）遇到会说话的老鼠「黑子」，和它说话。"],
    [[237], "去城里大垃圾桶", "诺城-地下通道", "到诺城城里的大垃圾桶（诺城 1,11 附近）下到【地下通道】（9,9）。"],
    [[238], "和小老鼠对话", "诺城-地下通道", "在地下通道（0,15）和小老鼠说话，得知它哥哥被抓去试验室。"],
    [[239], "去试验室救老鼠", "诺城-试验室", "从地下通道去【试验室】，找到被抓的同伴（12,1 附近）。"],
    [[240], "找到老鼠同伴", "诺城-试验室", "到试验室的笼子旁（12,3）和被关的老鼠说话。"],
    [[241], "找笼子钥匙", "诺城-试验室", "在试验室（6,16）找到钥匙。"],
    [[242], "打开笼子", "诺城-试验室", "回到笼子（12,3）打开笼门。"],
    [[243], "拿试验药水", "诺城-试验室", "到试验瓶（13,7）拿走药水。"],
    [[244], "对话老鼠同伴", "诺城-试验室", "再和老鼠同伴（12,1）说话，一起离开。"],
    [[245], "回地下通道", "诺城-地下通道", "从试验室出口（10,10 附近）返回【地下通道】。"],
    [[246], "跑路回学校", "诺城-地下通道", "被试验人员发现，从地下通道右侧的柱子逃回学校。"],
    [[247], "回学校", "诺城-教室", "回到学校教室。"],
    [[249], "回座位", "诺城-教室", "回自己的座位（14,11）继续上化学课。"],
    [[250], "去操场", "诺城-篮球场", "肚子疼起来了，跑去【篮球场】（12,11）找老师。"],
    [[251], "去篮球场看看黑子", "诺城-篮球场", "老师和同学都变成了石头——到篮球场（12,5）找黑子。"],
    [[252], "回教室看看", "诺城-教室", "回【教室】（9,4）看看同学们的情况。"],
    [[255], "找黑子商量", "诺城", "回诺城街上（24,19 或 23,19）找黑子商量怎么办。"],
    [[256], "去亚城", "诺城", "到诺城（0,14 或 0,16）的出口，选择是否回到天降世界。"]
  ].freeze

  # ---------------------------------------------------------------
  # 番外：天明线（百家村/野猪山林，变量 101）——[章节, 当前目标, 目标地点, 提示]
  # ---------------------------------------------------------------
  TM_MAPS = [67, 68, 69, 70, 71, 72, 73, 74].freeze
  TM = {}
  def self.add_tm(v, chapter, title, place, detail)
    TM[v] = [chapter, title, place, detail]
  end
  CH_TM = "番外·天明世界".freeze
  add_tm 0, CH_TM, "找朱重八打赌", "百家村",
    "去百家村（22,11）找朱重八，你们约好去野猪山林比试。"

  add_tm 1, CH_TM, "去野猪山林", "野猪山林",
    "从百家村去【野猪山林】，在（2,6 或 2,7）的小路进林子。"
  add_tm 2, CH_TM, "听朱重八说赌法", "野猪山林",
    "到野猪山林（3,7）找朱重八，他说你至少要抓 5 只鸟才算赢。"
  add_tm 3, CH_TM, "抓 5 只鸟", "野猪山林",
    "在野猪山林里凑够 5 只鸟，再回（3,7）找朱重八。"
  add_tm 4, CH_TM, "强盗进村了", "野猪山林",
    "朱重八说村里来了强盗，他要先回去看看，让你在（3,7）原地等着。"
  add_tm 5, CH_TM, "两个时辰后回村", "野猪山林",
    "两个时辰过去朱重八还没回来，到（3,7）看看，然后赶回百家村。"
  add_tm 6, CH_TM, "回百家村看看", "百家村",
    "回村后到（14,7）看看李阿姨家出了什么事。"
  add_tm 7, CH_TM, "阻止强盗", "百家村",
    "到百家村（19,5）面对强盗首领（战斗）。"
  add_tm 8, CH_TM, "与强盗首领战斗", "百家村",
    "在（19,5）继续剧情，郑明会被击飞。"
  add_tm 9, CH_TM, "醒来", "百家村",
    "郑明醒来后遇到了陆孤梵，到（19,5）继续对话。"

  # 五行阵（变量 26）阶段的提示：[当前目标, 提示]
  WUXING = {}
  WUXING[0] = ["去山洞迷宫追蒙面人", "从洛阳城东进入【山洞迷宫】，往（17,3）的深处走。"]
  WUXING[1] = ["跟到山洞迷宫深处", "蒙面人在（17,3）等你——走近后追他，到（17,2）会触发机关。"]
  WUXING[2] = ["掉进五行阵，和柳紫仪说话", "中了机关掉进【五行阵】，先和身边的柳紫仪（19,41）说话。"]
  WUXING[3] = ["在阵中找找出路", "到阵中（22,4 或 22,3）检查四周，找不到出路再回去。"]
  WUXING[4] = ["回去找柳紫仪商量", "回（19,41）和柳紫仪说话，两天两夜过去了。"]
  WUXING[5] = ["再听柳紫仪分析阵法", "再和柳紫仪（19,41）说话，她会说出五行相生的顺序。"]
  WUXING[6] = ["破五行阵：从「金」开始", "按相生顺序依次触发五处机关：西南（2,36）→ 东北（36,2）→ 东南（6,49）→ 西北（5,1）→ 东南（38,28）。每成功一处会听到「咯~~~」声。"]
  WUXING[7] = ["破五行阵：下一处机关", "继续按顺序触发：东北（36,2）→ 东南（6,49）→ 西北（5,1）→ 东南（38,28）。"]
  WUXING[8] = ["破五行阵：下一处机关", "继续按顺序触发：东南（6,49）→ 西北（5,1）→ 东南（38,28）。"]
  WUXING[9] = ["破五行阵：下一处机关", "继续按顺序触发：西北（5,1）→ 东南（38,28）。"]
  WUXING[10] = ["破五行阵：最后一处机关", "到最后的机关（38,28）触发，阵就破了。"]
  WUXING[11] = ["回洛阳城找乞丐", "从洛阳城东西侧（0,8~11）回【洛阳城】，到（51,13）找乞丐，给他 100 两会告诉你蒙面人的线索。"]

  # ---------------------------------------------------------------
  # 状态解析
  # ---------------------------------------------------------------
  def self.make(chapter, title, place, detail)
    { :chapter => chapter, :title => title, :place => place, :detail => detail }
  end

  def self.sw(i)
    $game_switches && $game_switches[i] ? true : false
  rescue Exception
    false
  end

  # 主界面 HUD 显示开关：借用原版空闲开关 19（事件与脚本均未使用）。
  # 存的是「隐藏」语义——默认 OFF，新存档 / 旧存档都默认显示 HUD。
  HIDE_SWITCH = 19

  def self.hud_visible?
    !sw(HIDE_SWITCH)
  end

  def self.toggle_hud_visible
    return false unless $game_switches
    $game_switches[HIDE_SWITCH] = !sw(HIDE_SWITCH)
    vis = hud_visible?
    @collapsed = false if vis
    vis
  rescue Exception
    false
  end

  # 收到侧边栏的状态：只在本次运行内记住（跨地图/进出菜单保持），
  # 重启游戏回到默认提示条；不占用存档开关。
  def self.collapsed?
    @collapsed == true
  end

  def self.set_collapsed(v)
    @collapsed = v ? true : false
  end

  def self.var(i)
    v = $game_variables ? $game_variables[i] : 0
    v.to_i
  rescue Exception
    0
  end

  def self.cond_ok?(cond)
    cond.all? { |c| c > 0 ? sw(c) : !sw(-c) }
  end

  def self.resolve
    return nil if $game_map.nil?
    mid = $game_map.map_id
    return resolve_nuo if NO_MAPS.include?(mid)
    return resolve_tm if TM_MAPS.include?(mid)
    v1 = var(1)
    if v1 >= 93
      hit = nil
      SW.each { |st| hit = st if cond_ok?(st[0]) }
      return make(hit[1], hit[2], hit[3], hit[4]) if hit
      w = var(26)
      if w >= 11
        return make("第八章 洛阳城", WUXING[11][0], "洛阳城", WUXING[11][1])
      end
      w = 0 if w < 0
      h = WUXING[w] || WUXING[0]
      if w <= 1
        return make("第八章 洛阳城", h[0], "洛阳城东→山洞迷宫", h[1])
      end
      ch = w <= 10 ? "第八章 五行阵" : "第八章 洛阳城"
      place = w <= 10 ? "五行阵" : "洛阳城"
      return make(ch, h[0], place, h[1])
    end
    row = VAR1[v1] || VAR1[93]
    make(row[0], row[1], row[2], row[3])
  end

  def self.resolve_nuo
    hit = nil
    NO.each { |st| hit = st if cond_ok?(st[0]) }
    return make("番外·阿诺创世纪", hit[1], hit[2], hit[3]) if hit
    st = NO[0]
    make("番外·阿诺创世纪", st[1], st[2], st[3])
  end

  def self.resolve_tm
    v = var(101)
    v = 0 if v < 0
    row = TM[v] || TM[9]
    make(row[0], row[1], row[2], row[3])
  end

  # 菜单任务页的详情文本（Game_Task 的简介格式：支持 \n、\c[n]）
  def self.briefing_text(info)
    return "" if info.nil?
    s = ""
    s << "\\c[6]【#{info[:chapter]}】\\c[0]\n"
    s << "\\c[4]目标：\\c[0]#{info[:title]}\n"
    s << "\\c[4]地点：\\c[0]#{info[:place]}\n"
    s << "\\c[9]提示：\\c[0]#{info[:detail]}"
    s
  end

  # 按像素宽度折行
  def self.wrap_text(bmp, text, max_w)
    lines = []
    text.to_s.split("\n", -1).each do |para|
      line = ""
      para.scan(/./m).each do |ch|
        if !line.empty? && bmp.text_size(line + ch).width > max_w
          lines << line
          line = ch
        else
          line << ch
        end
      end
      lines << line
    end
    lines
  end
  # ---------------------------------------------------------------
  # 地图 HUD
  # ---------------------------------------------------------------
  BAR_W = 272
  BAR_H = 66
  PANEL_W = 404
  HUD_Z = 9000
  HUD_X = 8
  HUD_Y = 8
  ICON_W = 40
  ICON_H = 40
  ICON_OPACITY = 170

  class BarWindow < Window_Base
    def initialize
      super(HUD_X, HUD_Y, BAR_W, BAR_H)
      self.z = HUD_Z
      self.back_opacity = 170
      self.opacity = 255
      self.active = false
      self.contents = Bitmap.new(width - 32, height - 32)
    end

    def hit?(x, y)
      return false unless visible
      x >= self.x && x < self.x + BAR_W && y >= self.y && y < self.y + BAR_H
    end

    # 右上角抽屉按钮的命中区（带一点外扩，手指好点）
    def collapse_hit?(x, y)
      return false unless visible
      return false if self.contents.nil?
      bx = self.x + 16 + self.contents.width - 30
      by = self.y + 16
      x >= bx && x < self.x + BAR_W && y >= by && y < by + 26
    end

    def refresh(info, expanded)
      self.contents.clear
      c = self.contents
      c.font.bold = true
      c.font.size = 11
      c.font.color = Color.new(255, 226, 150, 255)
      c.draw_text(0, 0, c.width - 28, 15, "◆ 主线  #{info[:chapter]}", 0)
      # 右上角折叠按钮：把整条提示收进左上角图标
      bx = c.width - 26
      c.fill_rect(Rect.new(bx, 0, 26, 17), Color.new(0, 0, 0, 110))
      c.font.bold = true
      c.font.size = 10
      c.font.color = Color.new(255, 226, 150, 255)
      c.draw_text(bx, 2, 26, 15, "◀", 1)
      c.font.bold = true
      c.font.size = 14
      c.font.color = Color.new(255, 255, 255, 255)
      c.draw_text(0, 14, c.width - 26, 20, info[:title], 0)
      c.font.bold = false
      c.font.size = 9
      c.font.color = Color.new(220, 220, 220, 170)
      c.draw_text(c.width - 26, 17, 26, 14, expanded ? "收起" : "详情", 2)
    end
  end

  # 收起后留在屏幕左上角的半透明小图标（Sprite，不占窗口皮肤边框）
  class IconSprite < Sprite
    def initialize
      super()
      self.x = HUD_X
      self.y = HUD_Y
      self.z = HUD_Z
      self.opacity = ICON_OPACITY
      self.visible = true
      bmp = Bitmap.new(ICON_W, ICON_H)
      bmp.fill_rect(Rect.new(0, 0, ICON_W, ICON_H), Color.new(18, 16, 26, 150))
      col = Color.new(255, 226, 150, 230)
      bmp.fill_rect(Rect.new(0, 0, ICON_W, 1), col)
      bmp.fill_rect(Rect.new(0, ICON_H - 1, ICON_W, 1), col)
      bmp.fill_rect(Rect.new(0, 0, 1, ICON_H), col)
      bmp.fill_rect(Rect.new(ICON_W - 1, 0, 1, ICON_H), col)
      bmp.font.bold = true
      bmp.font.size = 14
      bmp.font.color = Color.new(255, 226, 150, 255)
      bmp.draw_text(0, 2, ICON_W, 17, "◆", 1)
      bmp.font.size = 9
      bmp.font.color = Color.new(240, 240, 240, 255)
      bmp.draw_text(0, 21, ICON_W, 12, "主线", 1)
      self.bitmap = bmp
    end

    def hit?(x, y)
      visible && x >= self.x - 4 && x < self.x + ICON_W + 4 &&
        y >= self.y - 4 && y < self.y + ICON_H + 4
    end

    def dispose
      bmp = self.bitmap
      self.bitmap = nil
      bmp.dispose if bmp && bmp.respond_to?(:dispose)
      super
    end
  end

  class PanelWindow < Window_Base
    def initialize(info, lines)
      @lines = lines
      content_h = 60 + lines.size * 18 + 20
      super(HUD_X, HUD_Y + BAR_H + 4, PANEL_W, content_h + 32)
      self.z = HUD_Z - 1
      self.back_opacity = 215
      self.opacity = 255
      self.active = false
      self.contents = Bitmap.new(width - 32, height - 32)
      draw(info)
    end

    def hit?(x, y)
      x >= self.x && x < self.x + PANEL_W && y >= self.y && y < self.y + height
    end

    def draw(info)
      c = self.contents
      c.clear
      c.font.bold = true
      c.font.size = 15
      c.font.color = Color.new(255, 226, 150, 255)
      c.draw_text(0, 0, c.width, 20, "【#{info[:chapter]}】", 0)
      c.font.bold = false
      c.font.size = 14
      c.font.color = Color.new(255, 255, 255, 255)
      c.draw_text(0, 20, c.width, 20, "目标：#{info[:title]}", 0)
      c.font.size = 12
      c.font.color = Color.new(180, 220, 255, 255)
      c.draw_text(0, 40, c.width, 18, "地点：#{info[:place]}", 0)
      c.font.color = Color.new(235, 235, 235, 255)
      y = 60
      @lines.each do |ln|
        c.draw_text(0, y, c.width, 18, ln, 0)
        y += 18
      end
      c.font.size = 10
      c.font.color = Color.new(200, 200, 200, 170)
      c.draw_text(0, y + 3, c.width, 14, "轻点提示条展开/收起详情；点右上角 ◀ 收到左上角图标", 0)
    end
  end

  class Hud
    def initialize(collapsed = false)
      @bar = BarWindow.new
      @icon = IconSprite.new
      @icon.visible = false
      @panel = nil
      @info = nil
      @expanded = false
      @collapsed = false
      collapse_to_icon if collapsed
    end

    def set_info(info)
      @info = info
      return if @collapsed
      @bar.refresh(info, @expanded)
      rebuild_panel if @expanded
    end

    def toggle
      return if @collapsed
      @expanded = !@expanded
      if @expanded
        rebuild_panel
      else
        dispose_panel
      end
      @bar.refresh(@info, @expanded) if @info
    end

    def collapse
      return if @collapsed
      return unless @expanded
      @expanded = false
      dispose_panel
      @bar.refresh(@info, false) if @info
    end

    # 抽屉收起：提示条与详情都隐藏，只在左上角留一个半透明小图标
    def collapse_to_icon
      @expanded = false
      dispose_panel
      @collapsed = true
      @bar.visible = false if @bar
      @icon.visible = true if @icon
      TJMainQuest.set_collapsed(true)
    end

    # 点图标：重新展开成提示条
    def expand_from_icon
      return unless @collapsed
      @collapsed = false
      @icon.visible = false if @icon
      @bar.visible = true if @bar
      @bar.refresh(@info, false) if !@bar.nil? && @info
      TJMainQuest.set_collapsed(false)
    end

    def collapsed?
      @collapsed == true
    end

    def bar_hit?(x, y)
      !@collapsed && !@bar.nil? && @bar.hit?(x, y)
    end

    def collapse_btn_hit?(x, y)
      !@collapsed && !@bar.nil? && @bar.collapse_hit?(x, y)
    end

    def icon_hit?(x, y)
      @collapsed && !@icon.nil? && @icon.hit?(x, y)
    end

    def panel_hit?(x, y)
      !@collapsed && !@panel.nil? && @panel.hit?(x, y)
    end

    def panel_visible?
      !@panel.nil?
    end

    def rebuild_panel
      dispose_panel
      return if @info.nil?
      # 先按面板正文字号量宽度再折行（text_size 用的是当前 font）
      c = @bar.contents
      c.font.bold = false
      c.font.size = 12
      lines = TJMainQuest.wrap_text(c, @info[:detail], PANEL_W - 32)
      @panel = PanelWindow.new(@info, lines)
    end

    def dispose_panel
      return if @panel.nil?
      @panel.dispose
      @panel = nil
    end

    def dispose
      dispose_panel
      @bar.dispose if @bar
      @bar = nil
      @icon.dispose if @icon
      @icon = nil
    end
  end

  # ---------------------------------------------------------------
  # HUD 生命周期（由 Scene_Map 钩子驱动）
  # ---------------------------------------------------------------
  def self.active?
    @active == true
  end

  def self.on_map_start
    @active = true
    @key = nil
    @tick = 0
    @hud = hud_visible? ? Hud.new(@collapsed == true) : nil
    refresh_hud(true)
  end

  def self.on_map_end
    @active = false
    if @hud
      @hud.dispose
      @hud = nil
    end
    @key = nil
  end

  def self.on_map_update
    return unless @active && @hud
    @tick = (@tick || 0) + 1
    refresh_hud(false) if (@tick % 12).zero?
  end

  def self.refresh_hud(force)
    return if @hud.nil?
    info = resolve
    return if info.nil?
    key = [info[:chapter], info[:title], info[:place], info[:detail]]
    return if !force && key == @key
    @key = key
    @hud.set_info(info) if @hud
  end

  # 任务页底部开关的触摸命中（只在点中按钮矩形时才取 tap 边沿，避免误消费普通点击）
  def self.handle_task_toggle_tap
    return false unless defined?(Scene_Task) && $scene.is_a?(Scene_Task)
    win = $scene.instance_variable_get(:@tj_hud_toggle)
    return false if win.nil? || !win.visible
    return false unless defined?(TJTouch) && TJTouch.respond_to?(:tap_signal?)
    x = (Input.mouse_x || 0).to_i
    y = (Input.mouse_y || 0).to_i
    return false unless win.hit?(x, y)
    return false unless TJTouch.tap_signal?
    win.toggle
    true
  rescue Exception
    false
  end

  # 触摸命中：返回 true 表示已消费这次点击
  def self.handle_tap
    return false unless @active && @hud
    # 弹对话框时让点击照常用来推进对话，不去抢 HUD
    return false if $game_temp != nil && $game_temp.message_window_showing
    return false unless defined?(TJTouch) && TJTouch.respond_to?(:tap_signal?)
    return false unless TJTouch.tap_signal?
    x = (Input.mouse_x || 0).to_i
    y = (Input.mouse_y || 0).to_i
    if @hud.collapsed?
      # 只留下左上角小图标：点它展开回提示条
      if @hud.icon_hit?(x, y)
        @hud.expand_from_icon
        return true
      end
    else
      if @hud.collapse_btn_hit?(x, y)
        @hud.collapse_to_icon
        return true
      end
      if @hud.bar_hit?(x, y)
        @hud.toggle
        return true
      end
      if @hud.panel_visible? && @hud.panel_hit?(x, y)
        @hud.collapse
        return true
      end
      if @hud.panel_visible?
        @hud.collapse
      end
    end
    # 没点中 HUD：把边沿还给 TJTouch 的原始处理
    TJTouch.instance_variable_set(:@tap_prev, false)
    false
  end
end

# =====================================================================
# 接入一：菜单「系统 → 游戏帮助（任务页）」第一项 = 当前主线
# =====================================================================
if defined?(Game_Party) && defined?(Game_Task)
  class Game_Party
    unless method_defined?(:tjq_get_tasks_info_orig)
      alias_method :tjq_get_tasks_info_orig, :get_tasks_info
    end

    def get_tasks_info
      tjq_get_tasks_info_orig
      if @tasks_info
        info = TJMainQuest.resolve
        if info
          @tasks_info[1000] = Game_Task.new("\\c[6]主线任务", TJMainQuest.briefing_text(info))
        else
          @tasks_info.delete(1000)
        end
      end
    end

    unless method_defined?(:tjq_current_tasks_orig)
      alias_method :tjq_current_tasks_orig, :current_tasks
    end

    def current_tasks
      list = tjq_current_tasks_orig
      if @tasks_info && @tasks_info[1000]
        list.delete(1000)
        list.unshift(1000)
      end
      list
    end
  end
end

# =====================================================================
# 接入二：任务页底部的 HUD 显示开关
# =====================================================================
if defined?(Window_Base)
  module TJMainQuest
    class ToggleWindow < Window_Base
      def initialize
        super(240, 432, 400, 48)
        self.z = 500
        self.back_opacity = 230
        self.opacity = 255
        self.active = false
        self.contents = Bitmap.new(width - 32, height - 32)
        refresh
      end

      def hit?(x, y)
        visible && x >= self.x && x < self.x + width && y >= self.y && y < self.y + height
      end

      def refresh
        return if self.contents.nil?
        self.contents.clear
        c = self.contents
        on = TJMainQuest.hud_visible?
        c.font.bold = true
        c.font.size = 13
        c.font.color = Color.new(255, 226, 150, 255)
        c.draw_text(0, 1, 150, 16, "主界面主线提示：", 0)
        c.font.color = on ? Color.new(150, 255, 170, 255) : Color.new(190, 190, 190, 255)
        c.draw_text(150, 1, 44, 16, on ? "显示" : "隐藏", 0)
        c.font.bold = false
        c.font.size = 11
        c.font.color = Color.new(210, 210, 210, 200)
        c.draw_text(200, 3, 160, 16, "（点这里切换）", 2)
      end

      def toggle
        TJMainQuest.toggle_hud_visible
        refresh
        begin
          $game_system.se_play($data_system.decision_se)
        rescue Exception
        end
      end
    end
  end
end

if defined?(Scene_Task)
  class Scene_Task
    unless method_defined?(:tjq_scene_task_main)
      alias_method :tjq_scene_task_main, :main
    end

    def main
      @tj_hud_toggle = nil
      begin
        tjq_scene_task_main
      ensure
        if @tj_hud_toggle
          begin
            @tj_hud_toggle.dispose
          rescue Exception
          end
          @tj_hud_toggle = nil
        end
      end
    end

    unless method_defined?(:tjq_scene_task_update)
      alias_method :tjq_scene_task_update, :update
    end

    def update
      tjq_scene_task_update
      tjq_update_hud_toggle
    end

    def tjq_update_hud_toggle
      if @tj_hud_toggle.nil? && defined?(TJMainQuest::ToggleWindow)
        @tj_hud_toggle = TJMainQuest::ToggleWindow.new
      end
      return if @tj_hud_toggle.nil?
      showing = false
      begin
        showing = ($game_party.latest_task == 1000)
      rescue Exception
        showing = false
      end
      @tj_hud_toggle.visible = showing
    end
  end
end

# =====================================================================
# 接入三：Scene_Map 生命周期
# =====================================================================
if defined?(Scene_Map)
  class Scene_Map
    unless method_defined?(:tjq_scene_map_main)
      alias_method :tjq_scene_map_main, :main
    end

    def main
      TJMainQuest.on_map_start
      begin
        tjq_scene_map_main
      ensure
        TJMainQuest.on_map_end
      end
    end

    unless method_defined?(:tjq_scene_map_update)
      alias_method :tjq_scene_map_update, :update
    end

    def update
      TJMainQuest.on_map_update
      tjq_scene_map_update
    end
  end
end

# =====================================================================
# 接入四：触摸层 —— 点在 HUD / 任务页开关上先由主线提示消费，其余交还 TJTouch
# =====================================================================
if defined?(TJTouch)
  module TJTouch
    class << self
      if method_defined?(:process_click) && !method_defined?(:tjq_process_click_orig)
        alias_method :tjq_process_click_orig, :process_click

        def process_click
          return if TJMainQuest.handle_task_toggle_tap
          return if TJMainQuest.handle_tap
          tjq_process_click_orig
        end
      end
    end
  end
end
