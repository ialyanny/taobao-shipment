# 語言

- 一律使用繁體中文（Traditional Chinese）回覆使用者。
- 程式碼、變數名稱、指令輸出保持英文。

# 專案藍圖：淘寶集運管理系統（taobao-shipment）

## 📍 工作區與多 Agent 雲端協作規範（必讀）

- **主專案路徑**：`G:\我的雲端硬碟\2027 Antigravity\淘寶集運管理系統`（舊路徑 `C:\Opencode\淘寶集運管理系統` 已改為指向此處的目錄連結 Junction，勿於兩處重複建立獨立副本）。
- **Google 雲端硬碟 Git 安全準則**：
  - **嚴禁在本目錄直接執行 `git checkout gh-pages`**！Google Drive 桌面版背景同步 `.git/` 時切換分支極易鎖死 `.git/index.lock` 或產生衝突檔。
  - 本機工作目錄**永遠保持在 `master` 分支**。
  - **自動部署**：推送 `master`（`git push origin master`）後，GitHub Actions（`.github/workflows/deploy-pages.yml`）會自動將最新 PWA 檔案同步至 `gh-pages` 分支。
  - **本機立即同步（備援）**：若需在本機直接推送 `gh-pages`，請執行 `powershell -ExecutionPolicy Bypass -File .\deploy-gh-pages.ps1`（腳本會在系統 `%TEMP%` 獨立處理 `gh-pages`，完全不切換雲端硬碟內的分支）。

## 目標

為家庭集運打造單頁系統（`index.html`，PWA），串接大發集運（df.omszt.com）：
- 每人登入後登錄自己的包裹（單號/品項/金額），管理員可建立集運批次、核對到貨
- **大發同步**：一鍵把大發倉庫包裹資料（重量/到貨/備註/照片）拉進來；把確認的包裹推成預報
- ~~**淘寶訂單導入**~~：曾用 bookmarklet 一鍵帶入物流單號/品項/金額（2026-08-15 依使用者要求**全部移除**，申報恢復單一表單）

## 已完成 ✅

- [x] 基礎系統：登入（`ts_user` localStorage）、包裹登錄、待認領、批次、到貨核對、列印單
- [x] **人員帳號改存 Supabase＋後台管理**（2026-11-05）：前端不再有任何密碼（舊 `USER_PASSWORDS` 已移除）；`app_users`（bcrypt）/`app_sessions`（token 180 天）＋ RPC（`supabase-migration-app-users.sql`）；登入畫面姓名從 `app_list_names()` 讀；「後台管理」分頁可新增人員、設定/重設密碼、改名（連同 records.name）、設/取消管理員、停用/啟用、排序、刪除；每人可「修改密碼」；連錯 5 次鎖 5 分鐘；至少保留一位管理員、不能停用/刪除自己
- [x] 待認領包裹：管理員按「指定給…」可直接選人指定包裹（品項必填、金額可留空）；一般使用者仍是認領到自己名下（品項＋金額必填）（2026-11-05）
- [x] 大發登入＋一鍵同步（拉：重量/到貨/備註；推：預報 `member-package/save`）→ commit `3793b2e`
- [x] 大發照片同步（`queryImages`，縮圖＋燈箱）→ `066cb0e`；燈箱加旋轉/放大/縮小/重置 → `bacdd1a`；放大後可拖曳平移、工具列固定（避免圖片蓋住按鈕無法操作）→ `08d4b7c`；手機保留原生雙指縮放（放大/縮小鈕＋拖曳僅桌機）→ `9359492`；手機隱藏整排工具列、完全回到原樣 → `12b6640`；桌機滾輪縮放（0.25 階、0.5～4 倍）→ `b2c8ba3`
- [x] 同步優化：照片只查無照片/簽名7天內到期單＋同單去重（`photoUrlsFresh`）；待認領自動帶入大發品項；matched 去重計數 → `8613545`
- [x] LINE 到貨通知（半自動）：全數到貨後按人分組，每人一封＋「分享到 LINE」＋複製文字；批次卡常駐按鈕可重開 → `96ac0d7`（全自動需官方帳號＋家人加好友，暫不做）
- [x] LINE 訊息改試算表費用格式：運費＝重×海快單價、人民幣＝費用＋運費、台幣＝×匯率四捨五入；單價/匯率面板可調（預設 10/4.75）；小計＋本批合計（25 筆實例驗算與試算表一致，合計 1328）→ `64b9c15`；每人＋整批 Excel 下載（欄位同試算表，單號存文字）→ `50f6f0d`；LINE 文字恢復簡單格式（品項＋單號＋總金額，Excel 保留）→ `1d9a831`
- [x] 大發備註欄（客户备注）導入、管理員可編輯待認領備註 → `aa95f43`
- [x] PWA（manifest/icons/app shell/更新提示）→ `8986f18`
- [x] 淘寶導入 bookmarklet v1（個人淘寶登入、帶入待認領）→ `537d100` → **已移除** `47fe982`
- [x] 淘寶導入改用**物流單號**＋**勾選清單**（可勾選要載入哪幾筆、自動跳過已存在）→ `63ba493` → **已移除** `47fe982`
- [x] 淘寶導入直接掛到**登入者名下**、品項截**前 10 字**、金額自動帶入（不再走待認領）→ `700fe57` → **已移除** `47fe982`
- [x] 大發同步：物品欄空白時自動從系統 records 補入同單號品項（已存在分支逆向補入，`rec.item` 有值且大發空白 → `update.item_name`）→ `d23b702` → **已還原** `232b044`（改做補預報）
- [x] 大發同步：**補預報**——大發已有單號但物品空白、且系統有姓名品項時，自動推預報（`backfillDafaPackages`，`save` 原地更新不重複；YT8898714396181 實測驗證）→ `70d1eb5`；預報單價 0/空白/無效一律送 5 → `dcb5311`；補預報條件擴大為品項空白**或單價 0/空白**（9823140468352 案例）→ `030bea2`
  - 背景：系統給家人朋友同事用，金額 0 表示沒用親情卡代付；**系統原值保留**（方便對帳），僅送大發申報時 0/空白改 5
- [x] 大發對接實測除錯（2026-11-02，唯讀驗證，未送任何預報）：
  - **分頁 off-by-one（真 bug）**：大發 `pageNum` 是 **1 起算**（`pageNum=0` 與 `1` 回同一頁），舊碼從 0 開始 → 第一頁重複、**最後一頁永遠抓不到**（實測會少 76 筆，2021-11～2023-08 的舊包裹）。現改為 1 起算＋以 `id` 去重＋`maxPage` 上限
  - **已集運包裹不再回推大發（真 bug）**：`toForecast` 原本只濾 `name && item`，已入批次（`batchId != null`）與已到貨的包裹仍會被預報。現改為 `name && item && batchId == null && !arrived`
  - **推送前逐一確認單號**：新增 `dafaFindPackage(no)`（`query/page-list` + `firstWaybillNo` 過濾，任何狀態都算），大發已有就跳過（`skipped`），查詢失敗也跳過避免誤推。因此不再需要抓全部 4000+ 筆比對（原本每次同步 21 次請求）
  - **補預報保留大發原備註**：`dafaForecastPayload(r, preferRemark)`，優先沿用大發 `customerRemark`，不再被系統姓名覆蓋
  - **補預報不再要求姓名**：只要系統 `rec.item` 有值就補（待認領也可補品項）
  - 實測數據（2026-11-02）：大發總 4076 筆（900 已發運 3986、500 揀貨完成 5、990 取消 3、130 中轉上架 2、700 裝箱完成 2、997 銷毀 1、110 預報入庫 1）；倉內僅 3 筆；系統 56 筆（54 已集運、2 待集運）


- [x] Bug 修正與順暢度（2026-11-05）：
  - 勾到貨／全數到貨沒有寫入 `arrived_at` → 重新整理後到貨時間消失，且沒有集運倉到貨日的包裹會顯示「未到貨」。現在所有到貨／退回動作都同步 `arrived_at`，狀態以 `arrived` 為優先
  - 批次名稱用 `batches.length + 1` 會撞號（刪掉舊批次後）→ 改為接續最大號 `nextBatchName()`
  - `importTbOrders` 呼叫不存在的分頁 `switchTab('pending')` → 改 `register`
  - 一般使用者不能刪除已入批次的包裹；批次刪除改成一次 `.in()` 請求
  - 輪詢／即時更新：資料沒變不重畫（`dataSig`）；正在輸入時延後重畫（備註打到一半不會被蓋掉）；畫面在背景不輪詢、回前景立即更新；`fetchAll` 三張表並行
  - Esc 關閉視窗／燈箱；`sw.js` cache → v9

- [x] 家人可修改自己的包裹（2026-11-20）：原本「修改」只有管理員看得到，一般使用者只能刪除。現在一般使用者可改自己**尚未入批次、未到貨**包裹的單號／品項／金額（姓名鎖定、重量與到貨日不顯示）；入批次後按鈕停用。管理員修改時金額可留空（與「指定給…」一致）
  - Bug：修改／認領視窗金額 `0` 會被清成空白（`r.amount || ''`）；單號重複檢查改字串比對；單號撞到待認領包裹時提示「請改用認領」（原本顯示空白姓名）；修改視窗 Enter 會跳過單號欄；`sw.js` cache → v10
- [x] 大發集運狀態自動同步（2026-11-20）：一鍵同步時，系統中「有姓名、未入批次、未到貨、不在大發倉內」的包裹逐筆用 `firstWaybillNo` 查大發；狀態 500/700/900 → 自動放進系統批次（`applyDafaConsolidation`），批次名「集運批次 N（大發 <集運單號>）」，同一集運單號沿用同一批次；**大發集運單號欄位名尚未實測確認**（`DAFA_ORDER_FIELDS` 猜測清單＋regex），找不到時改用「（大發同步 M/D）」依日期分批，並在 console 印出包裹欄位供下次修正；狀態欄位讀 `packageStatus`（備援 `status`）。以模擬 API 測過分組、預報、重複同步不重建批次；`sw.js` → v11
- [x] 備註「郭武昌168」與重複包裹（2026-11-20）：大發包裹沒填客戶備註時，`remark`/`customerRemark` 會是**大發帳號名稱**（`settings.dafa_user`），同步與 xlsx 匯入現在忽略與帳號名相同的備註（`dafaRemarkOf`）。另 2026-11-20 11:29 一次大發同步在「本機資料過期」的裝置上執行，把 9 個已存在的單號又推播成待認領（DB 的 `records.order_no` **沒有 unique constraint**，23505 去重從未生效）→ `syncDafa` 與推播按鈕現在一律先 `refreshBeforeWrite()` 抓最新資料，抓不到就取消
  - 待辦：清掉重複資料後，在 Supabase 加 `order_no` unique index 做最後防線
- [x] **帳務結算＋轉帳追蹤＋Bug 修正（2026-11-28）**：
  - 新增 `supabase-migration-settlements.sql`（`settlements` 表，保存每批帳單明細快照與轉帳狀態 `unpaid`/`partial`/`paid`、實收金額、轉帳日期、備註）
  - 新增「帳務結算」分頁（`#tab-billing`）：管理員可在批次點「結算帳單」依帳務群組（預設 `小惠/弟→弟`、`武昌/曉君/君→我的淘寶`，可自訂）一鍵彙整親情卡代付與海快運費、支援追加木架費／直郵扣款等項目、建立獨立帳單、一鍵標記已轉帳、LINE 請款（明細／精簡兩模式）與 Excel 匯出；一般家人可看自己所屬帳單明細與是否已轉帳（唯讀）
  - Bug 修正：`syncDafa` 改回傳 Promise 避免按鈕提早解鎖、`applyData` 自動回填大發帳密欄、`openLineShare` 無到貨包裹不開空視窗、海快單價/匯率存 `settings`（預設 `10`/`5`）、修正台幣合計尾差、`renderRecords` 同步 `#selectAll` 狀態、金額欄新增親情卡說明與「自付（填 0）」鈕、清理殘留「淘寶訂單導入」卡片與 `sw.js`（v14）
  - **LINE 請款三模式升級**（2026-11-28）：「LINE 請款」支援 ① 清爽分段純文字（含品項、單號、運費、親情卡、台幣與合併人名）、② Canvas 一鍵產生 PNG 帳單明細圖片（複製圖片／分享圖片／下載 PNG）、③ LINE LIFF `shareTargetPicker` 原生 Flex Message 卡片（於「帳務結算 → LINE Flex 設定」填寫 `settings.line_liff_id` 即可啟用，附 5 步驟申請說明）
  - **淘寶截圖 AI 辨識＋智慧貼上＋電腦版 Chrome 擴充**（2026-11-28）：新增 `supabase-migration-vision-import.sql`（`app_secrets` 私密金鑰表 + `app_vision_status` / `app_set_vision_config` / `app_get_vision_config` RPC）；開放全體登入家人在「登錄包裹」直接上傳多張淘寶 App 截圖由 AI（Groq `qwen/qwen3.8-27b` 或 Gemini）辨識單號／品項／金額，或用智慧貼上解析，進入「匯入確認表」核對並一鍵切換自付 0／親情卡；另提供免上架的 `chrome-extension/` 電腦版 Chrome 擴充小工具資料夾（抓取訂單後以 `?tbimport=` 跳回確認表）；`sw.js` → v15
  - **LINE LIFF Flex PWA 跳轉循環修復**（2026-12-02）：iOS PWA 與 Safari 儲存隔離導致 `liff.login()` 後掉回 Safari 無法完成；改為 PWA 模式點擊傳送直接導向 `https://liff.line.me/<liffId>?flexbill=<id>` 喚起 LINE 內開啟；外部瀏覽器則用 `sessionStorage`＋`liffCleanUrl()` 避免循環，回跳 `?code=` 時自動 `liff.init()` 並重開請款視窗顯示持續狀態／錯誤訊息；`sw.js` → v16
- [x] **幽靈包裹根治＋全專案健檢優化＋大發帳密私密化＋雲端硬碟多 Agent 部署升級**（2026-12-13）：
  - **根治「待認領包裹」幽靈遺留問題**：
    1. 「待認領包裹」每列新增管理員 **「刪除」** 按鈕：刪除資料庫紀錄時，若大發狀態為 `110 預報入庫`（未實際入倉）自動呼叫 `/member-package/remove` 刪除大發錯誤預報；若為已入倉無主件則記入 `settings.ignored_pending_nos` 不再重複跳出（日後若有人重新登錄或認領該單號會自動解除略過）。
    2. 修正 `syncDafa()`：大發上狀態 `110`（無入庫時間、無重量）且本系統無紀錄的「孤兒預報」不再誤拉回「待認領包裹」，並在同步時自動從大發清除孤兒預報；同時自動清理本機無重量、無到貨日且已不在大發倉內的殘留空白待認領紀錄（並已清除線上卡住的 `773456618251741825`）。
    3. 管理員於「包裹總覽」刪除尚未到倉包裹或修改單號時，背景自動嘗試移除大發舊單號的 `110` 預報。
    4. 「登錄新包裹」與「修改包裹」加上單號空白自動清除、格式檢查與 **18～22 碼純數字（疑似淘寶訂單編號）防呆確認提示**。
  - **移除舊資料回灌地雷與查詢截斷風險**：移除 `SEED_RECORDS`（58 筆 7 月舊資料）在清空包裹時自動寫回資料庫的隱藏 Bug 與 `PENDING_PACKAGES` 舊按鈕；`fetchAll()` 改為依時間倒序分頁讀取（`fetchTableOrdered`），突破 Supabase 預設 1,000 筆上限。
  - **操作體驗優化**：「包裹總覽」新增**包裹狀態篩選**（全部／未集運／集運中／已到貨）與**即時關鍵字搜尋框**；「帳務結算」新增**歷史帳單搜尋框**（可搜單號／品項／批次／對象／備註）；「集運批次」每筆包裹新增 **「移出」** 按鈕可單筆退回待集運；後台人員改名同步更新 `billingGroups`；LIFF 設定說明改為建議 `Tall`。
  - **大發帳密移入私密表與唯一索引**：新增 `supabase-migration-security-and-indexes.sql`（自動把 `dafa_user`/`dafa_pass` 搬進 RLS 封鎖的 `app_secrets`，透過管理員專用 `app_get_dafa_config` / `app_set_dafa_config` RPC 存取，並建立 `records.order_no` 唯一索引）；前端具備向下相容保護，且非管理員不再載入大發帳密。
  - **遷至 Google 雲端硬碟＋免切分支部署**：專案正式遷至 `G:\我的雲端硬碟\2027 Antigravity\淘寶集運管理系統`，新增 `.github/workflows/deploy-pages.yml`、`.gitignore`、`deploy-gh-pages.ps1`，並清理 `gh-pages` 上殘留的 `tb-bookmarklet.js` / `tb-import-mobile.js`；`sw.js` → v17
- [x] **建立批次全選排除未到貨包裹**（2026-12-14）：`#selectAll` 全選僅勾選已到集運倉的「待集運」包裹、略過「未到貨」包裹；`createBatchFromSelected()` 與批次內「加入待集運（已到倉）包裹」下拉同步防呆；「包裹總覽」狀態篩選細分為「待集運」與「未到貨」；`sw.js` → v18
- [x] **LINE LIFF Flex Token 過期自動重登與桌面 PWA 修復**（2026-12-18）：
  - 僅行動裝置 PWA（`isMobileDevice() && isStandalonePwa()`）才跳轉 `liff.line.me`，桌面版 Chrome/Edge PWA 維持原地走 `liff.login()` + `shareTargetPicker`。
  - 新增外部瀏覽器 LINE Access Token 過期偵測（`401`/`403`/`token`/`expired` 等）自動 `liff.logout()` + `liff.login()`（以 `sessionStorage.ts_liff_reauth_tried` 防迴圈），並於請款視窗新增 **「重新登入 LINE」** 按鈕與完整錯誤碼顯示。
  - 修正 `readLiffLaunchParams()` 過早清理 URL 參數的時機（改於 `liff.init()` 成功後再清），並以 `hasFreshServerData` 確保回跳時等候最新帳單資料載入；`sw.js` → v19
- [x] **大字體一列一包裹帳單圖片 ＋ 未結帳款項自動合併請款**（2026-12-18）：
  - `renderBillCanvas()` 改為「一列一個包裹」卡片式排版並全面放大字體（品項 `27px`、金額 `29px`、單號／費用 `22px`、合計 `38px`，2x 解析度 `1440px` 寬），手機免放大即可清楚閱讀。
  - 同一對象若有多筆未結帳／部分收款帳單，開啟「LINE 請款」預設自動合併（附 `#chkBillMergeUnpaid` 勾選切換），同步產出合併後的 Flex 卡片、PNG 帳單圖片與純文字明細；`sw.js` → v20
- [x] **合併請款分批重新計數＋到貨日期標示＋緊湊大字體表格圖片**（2026-12-18）：
  - 合併多筆未結帳時，純文字、Flex 卡片與帳單圖片在每批次標上到貨日期（`YYYY/MM/DD 到貨`），且每批次包裹序號皆從 `1.` 重新計數。
  - `renderBillCanvas()` 維持原本 6 欄橫排表格結構，放大字體（品項／台幣 `22px`、單號 `18px`、重量／親情卡／運費 `20px`、合計 `34px`，`1560px` 寬）並消除中間多餘空白；`sw.js` → v21

## 待辦 🚧

- [x] 已於 Supabase SQL Editor 執行 `supabase-migration-security-and-indexes.sql`（2026-12-13 實測確認：`public.settings` 已無 `dafa_user`/`dafa_pass`、`app_secrets` 匿名直連 HTTP 401 封鎖、`app_get_dafa_config` RPC 與 `records.order_no` 唯一索引已生效）
- [ ] **安全性（後續進階）**：`records`／`batches`／`settings`／`settlements` 讀取與寫入目前仍為 anon RLS（方便前端直連與 Realtime）；若未來需完全封鎖外部 anon 寫入，可將資料表寫入全面改走帶 `p_token` 的 RPC
- [ ] 舊密碼與大發帳密曾出現在公開 repo 早期歷史中：家人登入後各自「修改密碼」；大發密碼建議到大發網站更換後在系統「儲存帳號」

## 資料夾結構

- `index.html`：主系統（單檔 PWA，含包裹登錄、AI 截圖／智慧貼上匯入、待認領管理、批次管理、帳務結算與轉帳追蹤）
- `sw.js`：Service Worker（v21）
- `supabase-migration-security-and-indexes.sql`：大發帳密移入 `app_secrets` 私密表 RPC ＋ `records.order_no` 唯一索引與時間索引
- `supabase-migration-vision-import.sql`：AI 截圖辨識私密金鑰表（`app_secrets`）與 RPC
- `chrome-extension/`：電腦版 Chrome / Edge 擴充套件（抓取淘寶訂單帶入確認表）
- `supabase-migration-settlements.sql`：帳務結算與收款追蹤資料表（`settlements`）
- `supabase-migration-app-users.sql`：人員帳號與後台管理（人員初始資料 SQL 含密碼，**不放 repo**）
- `.github/workflows/deploy-pages.yml`：`master` 推送後自動部署 PWA 檔案至 `gh-pages`
- `deploy-gh-pages.ps1`：免切分支的本機 `gh-pages` 部署腳本（使用系統 `%TEMP%`，避免雲端硬碟鎖定 `.git`）
- `manifest.webmanifest` / `icon-192.png` / `icon-512.png` / `apple-touch-icon.png`：PWA 檔案
- `code.gs` / `supabase-*.sql`：AppScript 與 Supabase 遷移腳本
- `count_records.ps1`：單號統計腳本
- `rdq/`：RDQ 需求規格卡（決策紀錄）

## 關鍵架構資訊

- 大發帳號密碼：存在 Supabase `settings`（`dafa_user` / `dafa_pass`），**不要寫進 repo（repo 是公開的）**；shopId `896115513910222848`；倉庫 **`TMYT-PT`** 廈門漳州倉
- 大發 API：登入 `POST /siteapi/collectionSite/mall/portal/auth/login`（token 在 response header `authorization`）、查包裹 `POST /member-package/query/page-list`、預報 `POST /member-package/save?untransfer=true`、照片 `POST /member-package/queryImages`、倉庫 `TMYT-PT`
- **大發分頁 `pageNum` 為 1 起算**（`0` 與 `1` 回同一頁）；`pageSize` 上限可用 200；`query/page-list` 支援 `firstWaybillNo` 精準查單筆（跨所有狀態）；狀態碼：110 預報入庫、120 已入庫、130 中轉上架、500 揀貨完成、700 裝箱完成、900 已發運、990 取消、997 銷毀
- **大發刪除包裹 API**：`POST /member-package/remove`，body `{"ids":["<memberPackageId>"]}`（`ids` 才有效，`param`／`id` 會回「失败」）；`memberPackageId` 取自 `query/page-list` 的 `id`
- 大發 API 有開 CORS（`access-control-allow-origin` 回 GitHub Pages 網域），瀏覽器可直連
- Supabase：ref `nutkocotbncqxgvjkfxi`，records 表欄位為 snake_case（`order_no`）；系統內 JS 用 camelCase，靠 `recRow()` 轉換
- 使用者：存在 Supabase `app_users`（後台管理分頁維護）；初始為 俊賢、榮吉、小惠、Hebe、弟、妹、育源、武昌、曉君，管理員 武昌、曉君；`DEFAULT_NAMES` 只在連不上資料庫且無快取時顯示
- 登入：`USER_KEY='ts_user'` 存 `{name, admin, token}`；啟動時 `app_session(token)` 背景驗證（失效自動登出、同步管理員權限）；人員清單快取 `ts_staff_v1`
- 人員 RPC：`app_list_names`、`app_login`（失敗回 `{error}` 不 raise，避免錯誤次數被 rollback）、`app_session`、`app_logout`、`app_change_my_password`、`app_list_users`、`app_add_user`、`app_set_password`、`app_update_user`、`app_rename_user`、`app_move_user`、`app_delete_user`；`app_users`/`app_sessions` 開 RLS 無 policy，前端只能透過 RPC 存取
- 部署：本機工作目錄位於 Google 雲端硬碟，**保持在 `master` 分支不要切換分支**；`git push origin master` 後由 GitHub Actions 自動同步至 `gh-pages`，或執行 `.\deploy-gh-pages.ps1` 於 `%TEMP%` 同步推送 `gh-pages`

## 注意事項 ⚠️

- 勿提交 `dafa_packages_20260812.xlsx`、`sensebar-agent-knowledge-vault-builder/`
- file:// 下 fetch/XHR 受 CORS 限制無法導入（測試用 http.server 或 GitHub Pages https 即可）
- 大發第三方導入需桌面端「集運助手」，無法純 API 繞過（需使用者淘寶登入 session）
- 淘寶導入已全部移除；iOS Safari／Android Chrome 皆封鎖 `javascript:` 書籤與網址列（實測確認），手機自動帶入淘寶訂單不可行
- GitHub Pages 部署更新偶發延遲（CDN 快取）；可用 gh-pages 分支空 commit（`git commit --allow-empty -m "chore: trigger pages rebuild"`）觸發重新發布
- 包裹照片存於阿里雲廣州 OSS（`sztwms.oss-cn-guangzhou.aliyuncs.com`）；若照片全部無法顯示，先換網路測試（2026-09-10 實測：WiFi 不行、切 4G 正常，程式與資料皆無問題）
- Obsidian vault：`D:\ObsidianVault`（目前僅 welcome.md；L3 筆記待建立）