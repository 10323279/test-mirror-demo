# syukei-sdhsumsmt06-pod-0（集計SV6（マスタ）・GKE）

| 項目 | 内容 |
|---|---|
| 用途 | 集計SV6（マスタ）の SMART のジョブ・画面（CGI） |
| 環境 | GCP trc-dwh-prd-279805・GKE smartserver-cluster-1（asia-northeast2-a）・名前空間 default の pod `syukei-sdhsumsmt06-pod-0` |
| IP | なし（GKE の pod） |
| 採取日 | 2026-12-10 |
| 採取方式 | 10.2.6.202 から本番旧機 10.2.3.230 の容器 cloud-image の `kubectl exec` で読むだけ（nice 19・ionice -c3・timeout）・**本番への書き込みなし** |
| 収録ファイル数 | 1104（この README を含む） |

## 収録した場所

| pod の中のパス | 本数 | 中身 |
|---|---|---|
| `/home/trial/SYS` | 644 | 業務の脚本（SMART のジョブ） |
| `/JOBGROUP/`（`/SYUKEI6`・`/ETLCOMMON` はここへのリンク） | 50 | ジョブ群の脚本（設定表 TBL はデータとして入れていない） |
| `/home/trial/public_html` | 1 | 画面（CGI・SEARCH・HTML） |
| `/home/SMART`・`/home/SMART_TRIAL`・`/home/SCRIPT`・`/var/www`・`/opt/mssql-tools` など | 残り | SMART の命令・イメージに入っている道具と設定 |

## 入れていないもの

- データ・ログ・控え: LOG・WORK・TMP・日付の目録・SEMAPHORE・`/RCV`・`/SND`・CSV・256 KB 以上のファイル・SMART の設定表（TBL など・DB への接続の表を含む）
- 資格情報らしいファイル（所在だけを採取物に残した）・シェルの履歴・バイナリ
- パスワードなどの値は `__REDACTED__` に置き換えた
