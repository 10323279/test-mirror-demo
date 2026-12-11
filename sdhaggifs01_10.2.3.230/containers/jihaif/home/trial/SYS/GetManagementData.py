# -*- coding: utf-8 -*-
import os, re, sys, json, time, requests, pandas as pd, datetime

DatetimeFrom = datetime.datetime.now().strftime("%Y/%m/%d")

if len(sys.argv) == 2:
    # Flg(0:日別, 1:時間帯), 日時(YYYYMMDDHH)
    date = str(sys.argv[1:])
    # 入力された日付がルールに準拠しているかどうかを判断する
    re_pattern = r"([0-9]{4})[/|-]{0,1}([0-9]{2})[/|-]{0,1}([0-9]{2})"
    pattern = re.compile(re_pattern)
    result = pattern.findall(date)
    if len(result) != 1:
        os._exit(0)
    year, month, day = result[0]
    DatetimeFrom = datetime.datetime(int(year), int(month), int(day)).strftime("%Y/%m/%d")


def request_post(header, param, url):
    fails = 0
    while True:
        try:
            if fails >= 5:
                break

            ret = requests.post(url, data=param, headers=header, timeout=10)

            if ret.status_code == 200:
                text = json.loads(ret.text)
            else:
                continue
        except:
            fails += 1
            print('ネットワークに問題が発生、再試行中:', fails)
        else:
            break
    return text


start = time.perf_counter()
print(start)

# 種別
SearchTags = {"1": "M&M", "3": "セット"}

# タイトル
title = ["日付", "店舗CD", "店舗名", "種別", "企画No", "企画名", "商品コード", "商品名", "終了日", "個数(レベル1)",
         "金額(レベル1)", "個数(レベル2)", "金額(レベル2)", "個数(レベル3)", "金額(レベル3)", "セット個数"]
out_datas = []

headers = {'Content-Type': 'application/json; charset=utf-8'}

postUrl = 'https://trialvenus.posaas.net/BackOfficeService.svc/GetManagementInitialData/1/00400/12391'
data = {"ManagementType": 12, "UserId": "90001026", "IsBOAccess": True}

payload = json.dumps(data)

datas = request_post(headers, payload, postUrl)
branch_datas = json.loads(datas['Datas'])['StoreList']
try:
    print(len(branch_datas))
    for data in branch_datas:
        # 企画No
        StoreCode = str(data['StoreCode']).zfill(5)
        # 企画名
        StoreName = data['StoreName']
        print(StoreCode, StoreName)

        postUrl = 'https://trialvenus.posaas.net/BackOfficeService.svc/GetManagementData/1/00400/12391'

        for SearchTag in list(SearchTags.keys()):
            data = {"ManagementType": 12, "UserId": "90001026", "IsBOAccess": True,
                    "SearchCondition": "{\"StoreCode\":" + StoreCode + ",\"SearchTag\":" + SearchTag + ",\"DatetimeFrom\":" + DatetimeFrom + "}"}

            payload = json.dumps(data)

            datas = request_post(headers, payload, postUrl)
            product_datas = json.loads(datas['Datas'])['DiscountMixMatchList']

            for data in product_datas:
                # 企画No
                DiscountMixMatchCode = data['DiscountMixMatchCode']
                # 企画名
                DiscountMixMatchName = data['DiscountMixMatchName']
                # 個数(レベル1)
                DiscountSetCount1 = data['DiscountSetCount1']
                # 個数(レベル2)
                DiscountSetCount2 = data['DiscountSetCount2']
                # 個数(レベル3)
                DiscountSetCount3 = data['DiscountSetCount3']
                # 金額(レベル1)
                DiscountSetPrice1 = data['DiscountSetPrice1']
                # 金額(レベル2)
                DiscountSetPrice2 = data['DiscountSetPrice2']
                # 金額(レベル3)
                DiscountSetPrice3 = data['DiscountSetPrice3']
                # 終了日
                EndDateTime = data['EndDateTime']
                products = data['ItemInfo']
                for product in products:
                    # 商品コード
                    ItemCode = product['ItemCode']
                    # 商品名
                    ItemName = product['ItemName']
                    # セット個数
                    SetQuantity = product['SetQuantity']
                    # 1.企画No 2.企画名 3.商品コード 4.商品名 5.終了日 6.個数(レベル1) 7.金額(レベル1)
                    # 8.個数(レベル2) 9.金額(レベル2) 10.個数(レベル3) 11.金額(レベル3) 12.セット個数
                    out_datas.append([DatetimeFrom, StoreCode, StoreName, SearchTags[SearchTag], DiscountMixMatchCode,
                                      DiscountMixMatchName, ItemCode, ItemName, EndDateTime, DiscountSetCount1,
                                      DiscountSetPrice1, DiscountSetCount2, DiscountSetPrice2, DiscountSetCount3,
                                      DiscountSetPrice3, SetQuantity])
except Exception as e:
    print(e)

postUrl = 'https://trialmercury.posaas.net/BackOfficeService.svc/GetManagementInitialData/1/00036/12391'
data = {"ManagementType": 12, "UserId": "90001026", "IsBOAccess": True}

payload = json.dumps(data)

datas = request_post(headers, payload, postUrl)
branch_datas = json.loads(datas['Datas'])['StoreList']

try:
    print(len(branch_datas))
    for data in branch_datas:
        # 企画No
        StoreCode = str(data['StoreCode']).zfill(5)
        # 企画名
        StoreName = data['StoreName']
        print(StoreCode, StoreName)

        postUrl = 'https://trialmercury.posaas.net/BackOfficeService.svc/GetManagementData/1/00036/12391'

        for SearchTag in list(SearchTags.keys()):
            data = {"ManagementType": 12, "UserId": "90001026", "IsBOAccess": True,
                    "SearchCondition": "{\"StoreCode\":" + StoreCode + ",\"SearchTag\":" + SearchTag + ",\"DatetimeFrom\":" + DatetimeFrom + "}"}

            payload = json.dumps(data)

            datas = request_post(headers, payload, postUrl)
            product_datas = json.loads(datas['Datas'])['DiscountMixMatchList']

            for data in product_datas:
                # 企画No
                DiscountMixMatchCode = data['DiscountMixMatchCode']
                # 企画名
                DiscountMixMatchName = data['DiscountMixMatchName']
                # 個数(レベル1)
                DiscountSetCount1 = data['DiscountSetCount1']
                # 個数(レベル2)
                DiscountSetCount2 = data['DiscountSetCount2']
                # 個数(レベル3)
                DiscountSetCount3 = data['DiscountSetCount3']
                # 金額(レベル1)
                DiscountSetPrice1 = data['DiscountSetPrice1']
                # 金額(レベル2)
                DiscountSetPrice2 = data['DiscountSetPrice2']
                # 金額(レベル3)
                DiscountSetPrice3 = data['DiscountSetPrice3']
                # 終了日
                EndDateTime = data['EndDateTime']
                products = data['ItemInfo']
                for product in products:
                    # 商品コード
                    ItemCode = product['ItemCode']
                    # 商品名
                    ItemName = product['ItemName']
                    # セット個数
                    SetQuantity = product['SetQuantity']
                    # 1.企画No 2.企画名 3.商品コード 4.商品名 5.終了日 6.個数(レベル1) 7.金額(レベル1)
                    # 8.個数(レベル2) 9.金額(レベル2) 10.個数(レベル3) 11.金額(レベル3) 12.セット個数
                    out_datas.append([DatetimeFrom, StoreCode, StoreName, SearchTags[SearchTag], DiscountMixMatchCode,
                                      DiscountMixMatchName, ItemCode, ItemName, EndDateTime, DiscountSetCount1,
                                      DiscountSetPrice1, DiscountSetCount2, DiscountSetPrice2, DiscountSetCount3,
                                      DiscountSetPrice3, SetQuantity])
except Exception as e:
    print(e)

if out_datas:
    df = pd.DataFrame(out_datas, columns=title)

    day = time.strftime('%Y%m%d', time.strptime(DatetimeFrom, '%Y/%m/%d'))
    file_path = "/JIHAXM/LV3/MIXMATCH/OBJECTLIST/" + str(day)

    if not os.path.exists(file_path):
        os.makedirs(file_path)

    primary_key = "店舗CD"
    for key, group in df.groupby(primary_key):
        group.to_csv(file_path + "/"  + key + ".csv", index=False, encoding="utf-8-sig")

end = time.perf_counter()
print(end)
execution_time = end - start
print("実行時間:", execution_time)
