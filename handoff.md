# Handoff — 淘寶集運管理系統（taobao-shipment）

## 📍 專案位置與多 Agent 協作必讀

- **正式工作目錄**：`G:\我的雲端硬碟\2027 Antigravity\淘寶集運管理系統`
  - 原 `C:\Opencode\淘寶集運管理系統` 已改為指向本資料夾的 Windows Junction（原未追蹤備份移至 `C:\Opencode\_old_淘寶集運管理系統_backup`）。
- **Git 分支與部署鐵律（Google Drive 防鎖死）**：
  - **請永遠停留在 `master` 分支開發與提交，不要在本目錄執行 `git checkout gh-pages`**（Google Drive 同步會鎖住 `.git/index.lock`）。
  - 推送 `git push origin master` 後，GitHub Actions（`.github/workflows/deploy-pages.yml`）會自動同步部署 `gh-pages`。
  - 若需本機立即同步 `gh-pages`，請執行：`powershell -ExecutionPolicy Bypass -File .\deploy-gh-pages.ps1`。

---

## ⏯️ 目前做到哪

**合併請款分批重新計數＋到貨日標示＋緊湊大字體表格圖片（2026-12-18，`sw.js` v21）**

### 本次完成內容
1. **根治「登錄包裹 → 待認領包裹」幽靈遺留問題**：
   - 已從線上資料庫清除卡住的錯誤單號 `773456618251741825`。
   - 「待認領包裹」新增管理員 **「刪除」** 按鈕：除刪除本機與 Supabase 紀錄外，若大發集運上該單號為 `110`（僅預報未入倉），自動呼叫大發 `/member-package/remove` 刪除預報；若為已入倉無主件則寫入 `settings.ignored_pending_nos` 略過清單不再重複拉回。
   - `syncDafa()` 同步邏輯升級：只有真正已入倉包裹（`120` / `130` 或有實際入庫時間／重量）才推入待認領；大發上狀態 `110` 且系統無紀錄的孤兒預報不再拉回待認領，並在同步時自動從大發刪除；同時自動清理本機無重量、無到貨日且已不在大發倉內的殘留空白待認領。
   - 管理員於「包裹總覽」刪除未入倉包裹或修改單號時，背景自動嘗試刪除大發上的舊 `110` 預報。
   - 「登錄新包裹」與「修改包裹」新增空白自動清理、單號格式檢查與 **18～22 碼純數字（疑似淘寶訂單編號）確認提醒**。
2. **移除舊資料回灌地雷與 1,000 筆查詢上限**：
   - 移除 `SEED_RECORDS`（清空資料時會自動灌回 58 筆 7 月舊包裹的隱藏 Bug）與 `PENDING_PACKAGES` 舊推播按鈕。
   - `fetchAll()` 改用 `fetchTableOrdered()` 依時間倒序分頁抓取，超過 1,000 筆也不截斷。
3. **日常操作與對帳優化**：
   - 「包裹總覽」新增**包裹狀態篩選**（全部／未集運／集運中／已到貨）與**關鍵字搜尋框**。
   - 「帳務結算」新增**歷史帳單搜尋框**（可搜單號、品項、對象、批次、備註）。
   - 「集運批次」每筆包裹新增 **「移出」** 按鈕，可單筆退回待集運而不必整批解散。
   - 後台人員改名同步更新 `billingGroups`；LIFF 申請說明更新為建議 `Tall`。
4. **安全性強化（`supabase-migration-security-and-indexes.sql`）**：
   - 新增 SQL 腳本將 `dafa_user` / `dafa_pass` 從公開 `settings` 自動搬入 RLS 保護的 `app_secrets`（由管理員 token RPC `app_get_dafa_config` / `app_set_dafa_config` 讀寫），並為 `records.order_no` 建立唯一索引；前端已做完整向下相容，非管理員不再載入大發帳密。
5. **雲端硬碟多 Agent 架構**：
   - 新增 `.github/workflows/deploy-pages.yml`、`deploy-gh-pages.ps1`、`.gitignore`，並清理 `gh-pages` 舊 `tb-*.js`。
6. **建立批次全選排除未到貨包裹（2026-12-14，`sw.js` v18）**：
   - `#selectAll` 全選僅勾選已到集運倉的「待集運」包裹，自動略過「未到貨」包裹；`createBatchFromSelected()` 與批次內「加入待集運包裹」下拉同步防呆。
   - 「包裹總覽」狀態篩選細分為「待集運」與「未到貨」，統計區亦同步區分待集運／未到貨件數。
7. **LINE LIFF Flex Token 過期自動重登與桌面 PWA 修復（2026-12-18，`sw.js` v19）**：
   - 僅行動裝置 PWA 才跳轉 `liff.line.me`，桌面版 PWA 維持原地 OAuth + `shareTargetPicker`。
   - 偵測外部瀏覽器 LINE Token 過期時自動登出重登（防迴圈保護），新增「重新登入 LINE」按鈕與詳細錯誤碼顯示；修正 `liff.init()` 前過早清網址與回跳等候最新伺服器資料的時序。
8. **大字體一列一包裹帳單圖片 ＋ 未結帳款項自動合併請款（2026-12-18，`sw.js` v20）**：
   - `renderBillCanvas()` 改為一列一個包裹卡片排版並放大字體（`22px～38px`，`1440px` 寬高畫質 PNG），手機閱讀更清晰。
   - 同一對象有多筆未結帳／部分收款帳單時，開啟「LINE 請款」預設自動合併為一張（可勾選切換單筆／合併），同步支援 Flex 卡片、PNG 圖片與純文字明細。
9. **合併請款分批重新計數＋到貨日標示＋緊湊大字體表格圖片（2026-12-18，`sw.js` v21）**：
   - 合併請款在各批次標註到貨日期（`YYYY/MM/DD 到貨`）且每批次包裹重新從 `1` 計數。
   - 帳單圖片恢復原本 6 欄橫排緊湊表格排版，放大各欄字體（`18px～34px`，`1560px` 寬）並消除中間多餘空白。

---

## ➡️ 下一步待辦

1. **`supabase-migration-security-and-indexes.sql` 已於 2026-12-13 執行並驗證生效**（`dafa_user`/`dafa_pass` 已自公開 `settings` 移除並鎖入 `app_secrets`、`records.order_no` 唯一索引已建立）。
2. 若 Chrome 瀏覽器先前有載入 `chrome-extension/`，因 `C:\Opencode\淘寶集運管理系統` 已建立 Junction 指向 `G:\我的雲端硬碟\2027 Antigravity\淘寶集運管理系統`，原路徑可無縫沿用；若在另一台有掛載 Google 雲端硬碟的電腦，可直接從 `G:\我的雲端硬碟\2027 Antigravity\淘寶集運管理系統\chrome-extension` 載入擴充套件。

## 🕐 最後更新

- 時間：2026-12-18
- 更新者：Antigravity
