#!/bin/bash
#
# BRANCH.JANUNITPRICE2.CGI >> 各店舗のJANの単価を取得し、DBへ登録する 
# Usage : BRANCH.JANUNITPRICE2.CGI [YYYYMMDD]
# Written by zhaijiayuan Date : 2026/01/27

# === 実行開始時間の記録 ===
script_start_time=$(date +%s)

# 環境変数設定
export PATH=/home/SMART_TRIAL:/home/SMART:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

# ログディレクトリ設定
logd=/tmp
exec 2>${logd}/LOG.$(basename $0).$(date +%Y%m%d).$(date +%H%M%S)_$$

echo "--- [$(date '+%H:%M:%S')] 処理開始 ---" >&2

#///////////////////////////////////////////////////////////
# 1. 日付・時間の算出
#///////////////////////////////////////////////////////////
if [ -n "$1" ]; then base_date="$1"; else base_date=$(date +%Y%m%d); fi
current_time=$(date +%H:%M:%S)
file_target_date=$(date -d "${base_date} 1 day ago" +%Y%m%d)
api_timestamp="$(date -d "${base_date} 2 days ago" +%Y-%m-%d)T${current_time}.0000000"

#///////////////////////////////////////////////////////////
# 2. パラメータと変数定義
#///////////////////////////////////////////////////////////
tmp=/tmp/$$-$(basename $0).$(date +%Y%m%d%H%M%S)
syscd="10244811"
tbld="/home/creat/work/${syscd}"

# マスタパス設定
gz_mst_branch="/SYUKEI6/LV3/MST/BRANCHES/VALID/${file_target_date}.gz"
gz_mst_jan="/SYUKEI6/LV3/MST/DIFPRODUCTS/VALID/${file_target_date}.gz"

# 子スクリプト
cgid_search="${tbld}/BRANCH.JANUNITPRICE2.SEARCH"
cgid_dbset="${tbld}/BRANCH.JANUNITPRICE.DBSET"

ERROR_EXIT() {
  echo "異常終了: $1 [時刻: $(date '+%H:%M:%S')]" >&2
  exit 1
}

echo "Content-type:text/plain;charset=UTF-8"
echo ""

# ///////////////////////////////////////////////////////////
# 3. 準備処理 (全店舗リスト取得)
# ///////////////////////////////////////////////////////////

echo "情報: 店舗リストの作成開始..." >&2

 if [ -s "${gz_mst_branch}" ]; then
     zcat "${gz_mst_branch}" | awk '$8 == "0001" && $27 == 0 {print $1}' | fmtfixed_str -c1 -w5 > "${tmp}_BranchCD"
 else
     ERROR_EXIT "店舗マスタが見つかりません: ${gz_mst_branch}"
 fi

 if [ ! -s "${tmp}_BranchCD" ]; then
     ERROR_EXIT "対象店舗リストが空です。"
 fi

# ///////////////////////////////////////////////////////////
# 4.APIデータ一括取得
# ///////////////////////////////////////////////////////////

echo "--- [$(date '+%H:%M:%S')] Phase 1: APIデータ取得開始 ---" >&2

while read -r store_code; do
    # API取得列: 1.ItemCode(20) 2.StoreCode 3.UnitPrice 4.LastUpdateDate
    "${cgid_search}" "${store_code}" "${tmp}_res_" "${api_timestamp}" >/dev/null 2>&1
    
    if [ $? -ne 0 ]; then
        echo "警告: データ取得失敗 [店舗: ${store_code}]" >&2
    else
        echo "完了: データ取得 [店舗: ${store_code}]" >&2
    fi
done < "${tmp}_BranchCD"

# ///////////////////////////////////////////////////////////
# 5. データ処理 (マスタ結合 & 桁数戻し & 分割) 
# ///////////////////////////////////////////////////////////

echo "--- [$(date '+%H:%M:%S')] Phase 2: データ加工（ストリームモード） ---" >&2

if ls "${tmp}_res_"* 1> /dev/null 2>&1; then
    # 1. マスタ側: 1.ItemCode(20) 2.Description 3.DescriptionShort

    zcat "${gz_mst_jan}" | selcol -c1 -c3 -c3 | ssort -k1 |
    #  1.ItemCode(20) 2.StoreCode 3.UnitPrice 4.LastUpdateDate

    hijoin -k1 - <(cat "${tmp}_res_"* | fmtfixed -w20 -c1 | ssort -k1) |
    # 1.ItemCode(20) 2.Description 3.DescriptionShort 4.StoreCode 5.UnitPrice 6.LastUpdateDate

    selcol -c1 -c4 -c2 -c3 -c5 -c6 |
    #  1.ItemCode(20) 2.StoreCode 3.Description 4.DescriptionShort 5.UnitPrice 6.LastUpdateDate

    awk -v t="${tmp}_split_" '{$1=substr($1,8,13); print > t $2}'
    #  1.ItemCode(13) 2.StoreCode 3.Description 4.DescriptionShort 5.UnitPrice 6.LastUpdateDate
    
    rm -f "${tmp}_res_"*
else
    ERROR_EXIT "加工対象のデータが存在しません。"
fi

# ///////////////////////////////////////////////////////////
# 6.  データベース登録
# ///////////////////////////////////////////////////////////

echo "--- [$(date '+%H:%M:%S')] Phase 3: データベース登録開始 ---" >&2

for file in "${tmp}_split_"*; do
    [ -e "$file" ] || continue
    store_id=$(echo "${file}" | awk -F_ '{print $NF}')
    
    "${cgid_dbset}" "$file" >/dev/null 2>&1
    
    if [ $? -ne 0 ]; then
         echo "異常: DB登録失敗 [店舗: ${store_id}]" >&2
    else
         echo "完了: DB登録 [店舗: ${store_id}]" >&2
    fi
done

# ///////////////////////////////////////////////////////////
# 7. 終了処理
# ///////////////////////////////////////////////////////////

rm -rf "${tmp}"* &>/dev/null
echo "--- [$(date '+%H:%M:%S')] 全処理完了 ---" >&2

script_end_time=$(date +%s)
elapsed_seconds=$((script_end_time - script_start_time))
formatted_time=$(date -u -d @"${elapsed_seconds}" +'%H:%M:%S')

echo "-------------------------------------------" >&2
echo " 実行集計レポート" >&2
echo "  - 合計実行時間 : ${formatted_time} (${elapsed_seconds}秒)" >&2
echo "-------------------------------------------" >&2

exit 0
