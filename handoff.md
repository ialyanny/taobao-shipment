# Handoff — 淘寶集運管理系統（taobao-shipment）

## ⏯️ 目前做到哪

**帳務結算與轉帳追蹤整合 + Bug 修正（2026-11-28）**

使用者需求：
1. 接手專案，找出並修正系統現有 bug 與清理殘留卡片
2. 整合 `D:\Dropbox\01-23淘寶.xlsm` 的算帳流程：每次集運自動計算各人（及合併群組）的運費與親情卡代付金額、永久保留每次集運明細、追蹤是否已轉帳

### 做了什麼

- 新增 `supabase-migration-settlements.sql`（`public.settlements` 表 + RLS + realtime）
- 新增「帳務結算」分頁（`#tab-billing`）及批次「結算帳單」流程（`#settleOverlay`）：
  - 依帳務群組自動合併（預設 `弟 + 小惠 → 弟`、`武昌 + 曉君 + 君 → 我的淘寶`，可在「帳務群組設定」調整）
  - 計算親情卡代付＋海快運費（`重量 × 單價`）＋台幣（`Math.round(總人民幣 × 匯率)`），支援追加額外項目（木架費、直郵扣款、折讓）與獨立帳單
  - 追蹤 `未轉帳` / `部分收款` / `已轉帳`（一鍵標記或編輯實收金額、轉帳日期、備註），頂部總覽待收款總額
  - 提供 LINE 請款三模式：新版清爽純文字（品項／單號／運費／親情卡／台幣清楚分列）、一鍵產生帳單圖片 PNG（複製／下載／分享）、以及 LINE LIFF `shareTargetPicker` Flex Message 卡片支援（`settings.line_liff_id`）
  - 支援 Excel 下載（欄位格式相容 `01-23淘寶.xlsm`）
  - 家人登入後可在「帳務結算」看自己所屬群組的帳單明細、未轉帳金額與歷史花費（唯讀）
- 修正已知 Bug：
  - `syncDafa()` 正確等待 `forecastDafaPackages`/`backfillDafaPackages` Promise 完成才解鎖按鈕
  - `applyData()` 自動回填 `dafaUser`/`dafaPass` 輸入框
  - `openLineShare()` 無已到貨包裹時直接提示，不再開啟空白視窗
  - 記憶海快單價與匯率到 `settings`（預設 `10`/`5`）；修正台幣合計尾差
  - `renderRecords()` 同步 `#selectAll` 勾選狀態
  - 金額欄加上親情卡說明與「自付（填 0）」快速按鈕
  - 移除舊「淘寶訂單導入」卡片與 `sw.js` v13 快取清單的舊 js

### 驗證

- Node 語法檢查與 Playwright 模擬 Supabase 端到端測試（含未執行 SQL 前的降級情境、管理員／家人權限隔離、群組合併結算、追加項目、標記已轉帳、手機 390px 檢查）

- **淘寶截圖 AI 辨識＋智慧貼上＋電腦版 Chrome 擴充（2026-11-28）**：
  - 新增 `supabase-migration-vision-import.sql`（`app_secrets` 私密金鑰表，無公開 policy，僅透過 RPC 存取）
  - 開放全體登入家人在「登錄包裹」使用多張淘寶截圖 AI 辨識（Groq / Gemini）、智慧文字貼上，並經「匯入確認表」核對單號／品項／親情卡（含一鍵設為自付 0 與 19 碼訂單編號防呆警告）
  - 後台管理新增「AI 截圖辨識設定」卡片（管理員更新／清除金鑰與模型）
  - 新增 `chrome-extension/` 免上架電腦版擴充套件資料夾，抓取淘寶已發貨訂單後導回系統確認表
  - `sw.js` 升至 `v16`
- **LINE LIFF Flex PWA 跳轉修復（2026-12-02）**：
  - iOS/Android 主畫面 PWA 直接導向 `https://liff.line.me/<liffId>?flexbill=<id>` 喚起 LINE 內開啟並自動彈出請款視窗
  - 外部瀏覽器登入以 `liffCleanUrl()` 與 `sessionStorage` 記住帳單，回跳 `?code=` 自動完成 `liff.init()` 並重開請款視窗，不再重複跳去 LINE 循環；新增 `#billFlexStatus` 持久狀態顯示

## 🚦 上線順序（重要）

1. 先到 Supabase Dashboard → SQL Editor 執行 `supabase-migration-settlements.sql`（已完成）與 `supabase-migration-vision-import.sql`（含寫入私密金鑰）
2. 確認無誤後再 commit / push `master` 並同步 `gh-pages`（`index.html`、`sw.js`）
   - 若先推前端再跑 SQL：系統仍可正常運作（已做降級保護），但「帳務結算」會提示先執行 SQL 才能儲存帳單

## ➡️ 下一步

- records / batches / settings / settlements 仍為 allow-all RLS（見 AGENTS.md 待辦「安全性」）
- `records.order_no` 建議清掉重複資料後加 unique index

## 🕐 最後更新

- 時間：2026-11-28
- 更新者：Antigravity
- Git push：⏳ 待使用者確認並執行 SQL 後再推
