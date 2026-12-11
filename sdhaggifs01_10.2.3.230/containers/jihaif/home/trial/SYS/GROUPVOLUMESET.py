#!/bin/env python3.6
# -*- coding:utf-8 -*-

import pandas as pd
import numpy as np
import psycopg2
import sys

def main(para):
    #dpath = 'D:' + os.sep + 'yz' + os.sep
    if para[3] is '_':
        para[3] = ''
    if para[7] is '_':
        para[7] = ''
    if para[8] is '_':
        para[8] = ''
    columns=['item_id','productname','theme','kate','digestivedays','volnume','authorcd','authorname','remarks']
    result=pd.DataFrame()

    conn = psycopg2.connect(database="commondb", user=para[9], password=para[10], host=para[6], port="5432")
    # conn = psycopg2.connect(database="commondb", user="pgsauser", password="__REDACTED__", host="10.100.1.44", port="5432")
    # conn = psycopg2.connect(database="student", user="postgres", password="__REDACTED__", host="localhost", port="5432")
    cur = conn.cursor()

    # cur.execute("select to_char(aaa,'yyyy-MM-dd'),to_char(aaa +'6 day','yyyy-MM-dd') from (select distinct st_date +cast(-1*(TO_NUMBER(to_char(st_date,'D'),'99')-2) ||' days' as interval) "
    #             "as aaa from cao.mt_promotion_groupvolumeset where themecd=" + para[1]  + " order by aaa) as bbb")
    # weeklist= cur.fetchall()


    cur.execute("select distinct "
            	"bdd.groupcd,coalesce(bg.groupname,'') as groupname,bdd.groupdetailcd,coalesce(bdd.groupdetailname,'') as groupdetailname,coalesce(bdss.groupdetailcd2,0) as groupdetailcd2,coalesce(bdss.groupdetailname,'') as groupdetailname2"
            " from "
            	"cao.mt_promotion_themeset pt "
           	"inner join "
           		"cao.mt_promotion_themegroup tg "
           	"on "
           		"pt.themecd=tg.themecd "
           	"inner join "
            	"cao.branchgroup bg "
            "on "
             	"bg.groupcd=tg.groupcd "
            "left join ("
                "select bd.* from cao.branchgroup_detail bd "
            	"INNER JOIN cao.branchgroup_detail_branch bdb ON bdb.groupcd = bd.groupcd "
                "AND bdb.groupdetailcd = bd.groupdetailcd) bdd "
           	"on bdd.groupcd=tg.groupcd  "
            "left JOIN ("
            "select bds.* from cao.branchgroup_detail_second bds "
             	"INNER JOIN cao.branchgroup_detail_branch_second bdbs ON bdbs.groupcd = bds.groupcd "
                "AND bdbs.groupdetailcd = bds.groupdetailcd "
				"AND bdbs.groupdetailcd2 = bds.groupdetailcd2) bdss "
            "ON bdss.groupcd = tg.groupcd "
            "AND bdss.groupdetailcd = bdd.groupdetailcd "
            "where "
             	"pt.themecd="+ para[1]+
            " order by bdd.groupcd,bdd.groupdetailcd,groupdetailcd2 asc")

    detailList=pd.DataFrame(cur.fetchall())
    detailList.columns=['groupcd','groupname','detail1','detail1name','detail2','detail2name']

    cur.execute("select * from cao.promotion_proc_groupvolumeset(" + para[1] + ",'" + para[7] + "','"  + para[8] + "','',3," + para[2] + ",'" + para[3] + "'," + para[4] + ") "
                "as dept(item_id character varying,productname character varying,theme character varying,kate character varying,digestivedays integer,volnume text,authorcd character varying,authorname character varying,remarks integer) where volnume is not NULL")

    # cur.execute("select * from cao.promotion_proc_groupvolumeset(7,'','','',3,10120242,'',-1) "
    #            "as dept(item_id character varying,productname character varying,theme character varying,kate character varying,digestivedays integer,volnume text,authorcd character varying,authorname character varying,remarks integer)  where volnume is not NULL")

    resultdata = []
    for row in cur:
        resultdata.append([row[0], row[1], row[2],row[3], row[4], row[5],row[6], row[7], row[8]])

    resultrow=np.shape(resultdata)[0]
    if resultrow <1:
        resultstr = pd.DataFrame(columns=['データがありません'])
        resultstr.to_csv(para[5] + '-dbdata-' + para[1],index=False)

    else:

        latlng = pd.DataFrame(resultdata)

        latlng.columns = columns

        df_data = latlng.copy()

        row=np.shape(df_data)[0]
        if row>0:
            result['JAN']=df_data['item_id'].copy()
            result['商品名'] = df_data['productname'].copy()
            result['テーマ'] = df_data['theme'].copy()
            result['カテゴリ'] = df_data['kate'].copy()
            result['消化日数'] = df_data['digestivedays'].copy()
            result['authorcd'] = df_data['authorcd'].copy()
            result['authorname'] = df_data['authorname'].copy()
            result['フラグ'] = df_data['remarks'].copy()

            colum = ',,,,,,'

            for i in range(row):

                data=df_data['volnume'][i]
                setList=set(data.split(','))

                while '' in setList:
                    setList.remove('')

                df_data['volnume'][i]=sorted(setList)

                volumeList=df_data['volnume'][i]
                detailColumn0=[]
                detailColumn2=[]
                detailColumn1 = []
                detailCorres=[]

                for x in range(len(volumeList) ):
                    if i==0:
                        result[volumeList[x].split(':')[0]]=''
                    result[volumeList[x].split(':')[0]][i]=volumeList[x].split(':')[1]
                for y in range(len(detailList)):
                    if y==0:
                        detailColumn0.append(str(detailList['groupcd'][y])+"_"+str(detailList['groupname'][y])+"標準陳列量")
                        detailCorres.append(str(detailList['groupcd'][y])+"_"+str(detailList['detail1'][y])+
                                            ":"+str(detailList['detail1name'][y]))
                        detailColumn2.append("")
                        detailColumn1.append(str(detailList['detail1name'][y]))
                        if detailList['detail2'][y]!=0:
                            detailColumn0.append(str(detailList['groupcd'][y]) + "_" + str(detailList['groupname'][y])+"標準陳列量")
                            detailCorres.append(
                                str(detailList['groupcd'][y]) + "_" + str(detailList['detail1'][y])+ "_" + str(detailList['detail2'][y])  +
                                ":" + str(detailList['detail2name'][y]))
                            detailColumn2.append(str(detailList['detail1name'][y]))
                            detailColumn1.append(str(detailList['detail2name'][y]))
                    elif detailList['groupcd'][y]!=detailList['groupcd'][y-1]:
                        detailColumn0.append(str(detailList['groupcd'][y]) + "_" + str(detailList['groupname'][y])+"標準陳列量")
                        detailCorres.append(str(detailList['groupcd'][y]) + "_" + str(detailList['detail1'][y]) +
                                            ":" + str(detailList['detail1name'][y]))
                        detailColumn2.append("")
                        detailColumn1.append(str(detailList['detail1name'][y]))
                        if detailList['detail2'][y] != 0:
                            detailColumn0.append(str(detailList['groupcd'][y]) + "_" + str(detailList['groupname'][y])+"標準陳列量")
                            detailCorres.append(
                                str(detailList['groupcd'][y]) + "_" + str(detailList['detail1'][y]) + "_" + str(
                                    detailList['detail2'][y]) +
                                ":" + str(detailList['detail2name'][y]))
                            detailColumn2.append(str(detailList['detail1name'][y]))
                            detailColumn1.append(str(detailList['detail2name'][y]))
                    elif detailList['groupcd'][y]==detailList['groupcd'][y-1]:
                        if detailList['detail1'][y]==detailList['detail1'][y-1]:
                            detailColumn0.append(str(detailList['groupcd'][y])+"_"+str(detailList['groupname'][y])+"標準陳列量")
                            detailCorres.append(
                                str(detailList['groupcd'][y]) + "_" + str(detailList['detail1'][y]) + "_" + str(
                                    detailList['detail2'][y]) +
                                ":" + str(detailList['detail2name'][y]))
                            detailColumn2.append(str(detailList['detail1name'][y]))
                            detailColumn1.append(str(detailList['detail2name'][y]))
                        else:
                            detailColumn0.append(str(detailList['groupcd'][y])+"_"+str(detailList['groupname'][y])+"標準陳列量")
                            detailCorres.append(
                                str(detailList['groupcd'][y]) + "_" + str(detailList['detail1'][y]) +
                                ":" + str(detailList['detail1name'][y]))
                            detailColumn2.append("")
                            detailColumn1.append(str(detailList['detail1name'][y]))
                            if detailList['detail2'][y] != 0:
                                detailColumn0.append(str(detailList['groupcd'][y]) + "_" + str(detailList['groupname'][y])+"標準陳列量")
                                detailCorres.append(
                                    str(detailList['groupcd'][y]) + "_" + str(
                                        detailList['detail1'][y]) + "_" + str(detailList['detail2'][y]) +
                                    ":" + str(detailList['detail2name'][y]))
                                detailColumn2.append(str(detailList['detail1name'][y]))
                                detailColumn1.append(str(detailList['detail2name'][y]))

            strdate= colum + ','.join(detailColumn0)
            strdate1=colum+','.join(detailColumn2)
            strdate2=result.columns.values.tolist()
            count = 0
            for i in detailCorres:
                list = i.split(":")
                if list[0] not in strdate2:
                    strdate2.insert(8 + count, list[0])
                count += 1

            for j in detailCorres:
                list = j.split(":")
                if strdate2.index(list[0]) >-1:
                    result.rename(columns={list[0]: list[1]}, inplace=True)
                    strdate2[strdate2.index(list[0])]=list[1]

            result = result.reindex(columns=strdate2, fill_value='')
            result.replace('-1','',inplace=True)

            result['ユーザーCD']=result['authorcd']
            result['ユーザー名'] = result['authorname']
            result = result.drop(['authorcd','authorname'],axis=1)

            result.to_csv(para[5] + '-dbdata-' + para[1],index=False)
            #
            with open(para[5] + '-dbdata-' + para[1], 'r+', encoding='utf-8') as f:
                content = f.read()
                f.seek(0, 0)
                f.write(strdate + '\n' + strdate1+ '\n' + content)


if __name__ == "__main__":
    main(sys.argv)
    # main(['7','7','1','1','1','1','1','1','1'])

