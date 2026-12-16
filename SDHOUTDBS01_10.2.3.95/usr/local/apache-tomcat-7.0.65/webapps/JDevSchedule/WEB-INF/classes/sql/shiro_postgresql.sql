/*
PostgreSQL Backup
Database: jdevtemplatepostgre/public
Backup Time: 2018-09-14 17:01:39
*/

DROP SEQUENCE IF EXISTS "public"."event_id_seq";
DROP SEQUENCE IF EXISTS "public"."event_id_sys_menu";
DROP SEQUENCE IF EXISTS "public"."event_id_sys_role";
DROP SEQUENCE IF EXISTS "public"."event_id_sys_role_menu";
DROP SEQUENCE IF EXISTS "public"."event_id_sys_user";
DROP SEQUENCE IF EXISTS "public"."event_id_sys_user_role";
DROP TABLE IF EXISTS "public"."category";
DROP TABLE IF EXISTS "public"."chen10121578";
DROP TABLE IF EXISTS "public"."dubbotest";
DROP TABLE IF EXISTS "public"."frameblod";
DROP TABLE IF EXISTS "public"."personnel";
DROP TABLE IF EXISTS "public"."product";
DROP TABLE IF EXISTS "public"."student_10125146";
DROP TABLE IF EXISTS "public"."student";
DROP TABLE IF EXISTS "public"."sys_log";
DROP TABLE IF EXISTS "public"."sys_menu";
DROP TABLE IF EXISTS "public"."sys_menu_test";
DROP TABLE IF EXISTS "public"."sys_role";
DROP TABLE IF EXISTS "public"."sys_role_menu";
DROP TABLE IF EXISTS "public"."sys_user";
DROP TABLE IF EXISTS "public"."sys_user_role";
DROP TABLE IF EXISTS "public"."t_d_book";
DROP TABLE IF EXISTS "public"."t_resource";
DROP TABLE IF EXISTS "public"."t_role";
DROP TABLE IF EXISTS "public"."test";
DROP TABLE IF EXISTS "public"."test_user";
CREATE SEQUENCE "public"."event_id_seq" 
INCREMENT 1
MINVALUE  1
MAXVALUE 9223372036854775807
START 1
CACHE 1;
CREATE SEQUENCE "public"."event_id_sys_menu" 
INCREMENT 6
MINVALUE  1
MAXVALUE 9223372036854775807
START 1
CACHE 1;
CREATE SEQUENCE "public"."event_id_sys_role" 
INCREMENT 1
MINVALUE  1
MAXVALUE 9223372036854775807
START 1
CACHE 1;
CREATE SEQUENCE "public"."event_id_sys_role_menu" 
INCREMENT 223
MINVALUE  1
MAXVALUE 9223372036854775807
START 1
CACHE 1;
CREATE SEQUENCE "public"."event_id_sys_user" 
INCREMENT 1
MINVALUE  1
MAXVALUE 9223372036854775807
START 1
CACHE 1;
CREATE SEQUENCE "public"."event_id_sys_user_role" 
INCREMENT 1
MINVALUE  1
MAXVALUE 9223372036854775807
START 1
CACHE 1;
CREATE TABLE "public"."category" (
  "CId" int8 NOT NULL DEFAULT NULL,
  "CName" varchar(80) COLLATE "pg_catalog"."default" DEFAULT NULL
)
;ALTER TABLE "public"."category" OWNER TO "postgres";
CREATE TABLE "public"."chen10121578" (
  "id" int8 NOT NULL DEFAULT NULL,
  "name" varchar(255) COLLATE "pg_catalog"."default" DEFAULT NULL
)
;ALTER TABLE "public"."chen10121578" OWNER TO "postgres";
CREATE TABLE "public"."dubbotest" (
  "userid" int8 DEFAULT NULL,
  "username" varchar(255) COLLATE "pg_catalog"."default" DEFAULT NULL
)
;ALTER TABLE "public"."dubbotest" OWNER TO "postgres";
CREATE TABLE "public"."frameblod" (
  "frameID" int8 NOT NULL DEFAULT 0::bigint,
  "frameName" varchar(255) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "frameCategory" varchar(255) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "frameIntroduce" varchar(255) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "createUserID" int8 DEFAULT NULL,
  "createTime" timestamp(6) DEFAULT NULL,
  "updateUserID" int8 DEFAULT NULL,
  "updateTime" timestamp(6) DEFAULT NULL
)
;ALTER TABLE "public"."frameblod" OWNER TO "postgres";
CREATE TABLE "public"."personnel" (
  "userID" int8 NOT NULL DEFAULT NULL,
  "userName" varchar(255) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "userPassword" varchar(255) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "userAge" int8 DEFAULT NULL,
  "createUserID" int8 DEFAULT NULL,
  "createTime" timestamp(6) DEFAULT NULL,
  "updateUserID" int8 DEFAULT NULL,
  "updateTime" timestamp(6) DEFAULT NULL
)
;ALTER TABLE "public"."personnel" OWNER TO "postgres";
CREATE TABLE "public"."product" (
  "PId" int8 NOT NULL DEFAULT NULL,
  "PcategoryId" int8 DEFAULT NULL,
  "PName" varchar(80) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "PersonnelId" int8 DEFAULT NULL
)
;ALTER TABLE "public"."product" OWNER TO "postgres";
CREATE TABLE "public"."student_10125146" (
  "sno" int8 NOT NULL DEFAULT NULL,
  "sname" varchar(30) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "saddress" varchar(100) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "ssex" varchar(13) COLLATE "pg_catalog"."default" DEFAULT NULL
)
;ALTER TABLE "public"."student_10125146" OWNER TO "postgres";
CREATE TABLE "public"."student" (
  "sno" int8 NOT NULL DEFAULT NULL,
  "sname" varchar(30) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "saddress" varchar(100) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "ssex" varchar(13) COLLATE "pg_catalog"."default" DEFAULT NULL
)
;ALTER TABLE "public"."student" OWNER TO "postgres";
CREATE TABLE "public"."sys_log" (
  "id" int8 NOT NULL DEFAULT nextval('event_id_seq'::regclass),
  "username" varchar(50) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "operation" varchar(50) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "method" varchar(200) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "params" varchar(5000) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "ip" varchar(64) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "create_date" timestamp(6) DEFAULT NULL
)
;ALTER TABLE "public"."sys_log" OWNER TO "postgres";
CREATE TABLE "public"."sys_menu" (
  "menu_id" int8 NOT NULL DEFAULT nextval('event_id_sys_menu'::regclass),
  "parent_id" int8 DEFAULT NULL,
  "name" varchar(50) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "url" varchar(200) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "perms" varchar(500) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "type" int8 DEFAULT NULL,
  "icon" varchar(50) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "order_num" int8 DEFAULT NULL
)
;ALTER TABLE "public"."sys_menu" OWNER TO "postgres";
CREATE TABLE "public"."sys_menu_test" (
  "menu_id" int8 NOT NULL DEFAULT NULL,
  "parent_id" int8 DEFAULT NULL,
  "name" varchar(50) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "url" varchar(200) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "perms" varchar(500) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "type" int8 DEFAULT NULL,
  "icon" varchar(50) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "order_num" int8 DEFAULT NULL
)
;ALTER TABLE "public"."sys_menu_test" OWNER TO "postgres";
CREATE TABLE "public"."sys_role" (
  "role_id" int8 NOT NULL DEFAULT nextval('event_id_sys_role'::regclass),
  "role_name" varchar(100) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "remark" varchar(100) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "create_user_id" int8 DEFAULT NULL,
  "create_time" timestamp(6) DEFAULT NULL
)
;ALTER TABLE "public"."sys_role" OWNER TO "postgres";
CREATE TABLE "public"."sys_role_menu" (
  "id" int8 NOT NULL DEFAULT nextval('event_id_sys_role_menu'::regclass),
  "role_id" int8 DEFAULT NULL,
  "menu_id" int8 DEFAULT NULL
)
;ALTER TABLE "public"."sys_role_menu" OWNER TO "postgres";
CREATE TABLE "public"."sys_user" (
  "user_id" int8 NOT NULL DEFAULT nextval('event_id_sys_user'::regclass),
  "username" varchar(50) COLLATE "pg_catalog"."default" NOT NULL DEFAULT NULL,
  "password" varchar(100) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "email" varchar(100) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "mobile" varchar(100) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "status" int8 DEFAULT NULL,
  "create_user_id" int8 DEFAULT NULL,
  "create_time" timestamp(6) DEFAULT NULL
)
;ALTER TABLE "public"."sys_user" OWNER TO "postgres";
CREATE TABLE "public"."sys_user_role" (
  "id" int8 NOT NULL DEFAULT nextval('event_id_sys_user_role'::regclass),
  "user_id" int8 DEFAULT NULL,
  "role_id" int8 DEFAULT NULL
)
;ALTER TABLE "public"."sys_user_role" OWNER TO "postgres";
CREATE TABLE "public"."t_d_book" (
  "id" varchar(100) COLLATE "pg_catalog"."default" NOT NULL DEFAULT NULL,
  "name" varchar(200) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "groupid" int8 DEFAULT NULL,
  "comment" varchar(500) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "image" varchar(50) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "lendtoflg" int8 DEFAULT NULL,
  "lendtouserid" int8 DEFAULT NULL,
  "lendtoStartTime" date DEFAULT NULL,
  "lendtoEndTime" date DEFAULT NULL,
  "buyTime" date DEFAULT NULL
)
;ALTER TABLE "public"."t_d_book" OWNER TO "postgres";
CREATE TABLE "public"."t_resource" (
  "id" int8 NOT NULL DEFAULT NULL,
  "name" varchar(20) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "permission" varchar(40) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "url" varchar(40) COLLATE "pg_catalog"."default" DEFAULT NULL
)
;ALTER TABLE "public"."t_resource" OWNER TO "postgres";
CREATE TABLE "public"."t_role" (
  "id" int8 NOT NULL DEFAULT NULL,
  "name" varchar(20) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "sn" varchar(20) COLLATE "pg_catalog"."default" DEFAULT NULL
)
;ALTER TABLE "public"."t_role" OWNER TO "postgres";
CREATE TABLE "public"."test" (
  "id" int8 NOT NULL DEFAULT NULL,
  "name" varchar(50) COLLATE "pg_catalog"."default" DEFAULT NULL
)
;ALTER TABLE "public"."test" OWNER TO "postgres";
CREATE TABLE "public"."test_user" (
  "id" varchar(20) COLLATE "pg_catalog"."default" NOT NULL DEFAULT NULL,
  "name" varchar(50) COLLATE "pg_catalog"."default" DEFAULT NULL,
  "age" int8 DEFAULT NULL
)
;ALTER TABLE "public"."test_user" OWNER TO "postgres";
BEGIN;
LOCK TABLE "public"."category" IN SHARE MODE;
DELETE FROM "public"."category";
INSERT INTO "public"."category" ("CId","CName") VALUES (1, 'JAVA书籍'),(2, 'C#书籍'),(3, 'C++书籍'),(4, 'PHP书籍');
COMMIT;
BEGIN;
LOCK TABLE "public"."chen10121578" IN SHARE MODE;
DELETE FROM "public"."chen10121578";
INSERT INTO "public"."chen10121578" ("id","name") VALUES (1, 'chen'),(2, 'feifei');
COMMIT;
BEGIN;
LOCK TABLE "public"."dubbotest" IN SHARE MODE;
DELETE FROM "public"."dubbotest";
INSERT INTO "public"."dubbotest" ("userid","username") VALUES (1, 'dubbotest'),(2, 'duubotest2'),(3, 'rpc'),(4, 'rpctest'),(5, 'tcp'),(6, 'http');
COMMIT;
BEGIN;
LOCK TABLE "public"."frameblod" IN SHARE MODE;
DELETE FROM "public"."frameblod";
COMMIT;
BEGIN;
LOCK TABLE "public"."personnel" IN SHARE MODE;
DELETE FROM "public"."personnel";
INSERT INTO "public"."personnel" ("userID","userName","userPassword","userAge","createUserID","createTime","updateUserID","updateTime") VALUES (1, 'RD组员1', '23', 27, 1, '2017-04-27 00:30:01', 2, '2017-04-28 21:02:01'),(2, 'RD组员2', '123', 31, 1, '2017-04-11 01:03:00', 2, '2017-09-29 08:00:00');
COMMIT;
BEGIN;
LOCK TABLE "public"."product" IN SHARE MODE;
DELETE FROM "public"."product";
INSERT INTO "public"."product" ("PId","PcategoryId","PName","PersonnelId") VALUES (1, 2, 'C#高级编程', 1),(2, 2, '深入理解C#', 1),(3, 3, 'C++语言的设计', 2),(4, 3, 'Think in C++', 2),(5, 4, 'PHP web开发', 1),(6, 4, 'PHP5应用实战', 1),(7, 1, 'JAVA面向对象', 2),(8, 1, 'JAVA核心技术', 2),(9, 5, 'Python入门教程', NULL),(10, 5, 'Python入门教程', NULL),(11, 5, 'Python入门教程', NULL);
COMMIT;
BEGIN;
LOCK TABLE "public"."student_10125146" IN SHARE MODE;
DELETE FROM "public"."student_10125146";
INSERT INTO "public"."student_10125146" ("sno","sname","saddress","ssex") VALUES (2, 'Modifyer', 'Modifyer', '女'),(1001, 'yufengyun', 'yufengyun', '女'),(1002, 'yufengyun', 'yufengyun', '女'),(1003, 'yufengyun', 'yufengyun', '女'),(1004, 'yufengyun', 'yufengyun', '女'),(1007, 'yufengyun', 'yufengyun', '女'),(1008, 'yufengyun', 'yufengyun', '女'),(1009, 'yufengyun', 'yufengyun', '女'),(1010, 'yufengyun', 'yufengyun', '女'),(1012, 'yufengyun', 'yufengyun', '女'),(1013, 'yufengyun', 'yufengyun', '女'),(1014, 'yufengyun', 'yufengyun', '女'),(1015, 'yufengyun', 'yufengyun', '女'),(1016, 'yufengyun', 'yufengyun', '女'),(1017, 'yufengyun', 'yufengyun', '女'),(1018, 'yufengyun', 'yufengyun', '女'),(1019, 'yufengyun', 'yufengyun', '女'),(1020, 'yufengyun', 'yufengyun', '女'),(10022, 'JUnitTester', '', ''),(10125146, '1', '1', ''),(10125147, '2', '2', '');
COMMIT;
BEGIN;
LOCK TABLE "public"."student" IN SHARE MODE;
DELETE FROM "public"."student";
INSERT INTO "public"."student" ("sno","sname","saddress","ssex") VALUES (10001, 'YUANMINGYIN', 'YANTAISHI KAIFAQU YEDAKEJI PARK', 'MALE'),(10003, 'yu fengyun', 'yu fengyun', 'MALES'),(10004, 'yuanmy1', 'YANTAISHI KAIFAQU YEDAKEJI PARK1', 'MALES'),(10005, 'yuanmy1', 'YANTAISHI KAIFAQU YEDAKEJI PARK1', 'MALES'),(10006, 'yuanmy1', 'YANTAISHI KAIFAQU YEDAKEJI PARK1', 'MALES'),(10007, 'modiff-yuanmy10007', 'modiff-YANTAISHI KAIFAQU YEDAKEJI PARK 10007-1490688542803', 'modiff-MALES'),(10008, 'modiff-yuanmy10008', 'modiff-YANTAISHI KAIFAQU YEDAKEJI PARK 10008-1490688542803', 'modiff-MALES'),(10009, 'modiff-yuanmy10009', 'modiff-YANTAISHI KAIFAQU YEDAKEJI PARK 10009-1490688542803', 'modiff-MALES'),(10010, 'modiff-yuanmy10010', 'modiff-YANTAISHI KAIFAQU YEDAKEJI PARK 10010-1490688542803', 'modiff-MALES'),(10011, 'yuanmy10010', 'Transcation test', ''),(10014, 'Modifyer', 'cache address', ''),(10015, 'ARTestUser', '', ''),(10016, 'yuanmy1', 'YANTAISHI KAIFAQU YEDAKEJI PARK1', 'MALES'),(10017, 'yuanmy1', 'YANTAISHI KAIFAQU YEDAKEJI PARK1', 'MALES'),(10018, 'xiao huihui', 'kai fa qu', ''),(10019, 'xiao huihui', 'kai fa qu', ''),(10020, 'xiao huihui', 'kai fa qu', ''),(10021, 'xiao huihui', 'kai fa qu', ''),(10022, 'xiao huihui', 'kai fa qu', ''),(10023, 'xiao huihui', 'kai fa qu', ''),(10024, 'xiao huihui', 'kai fa qu', ''),(10025, 'xiao huihui', '????', ''),(10026, 'xiao huihui', 'kai fa qu', ''),(10027, 'xiao huihui', 'kai fa qu', ''),(10028, 'xiao huihui', 'kai fa qu', ''),(10029, 'xiao huihui', 'kai fa qu', ''),(20001, 'xiao huihui', 'kai fa qu', ''),(20002, 'xiao huihui', 'kai fa qu', ''),(20005, 'xiao huihui', 'kai fa qu', ''),(20006, 'xiao huihui', 'kai fa qu', ''),(20008, 'xiao huihui', 'kai fa qu', '?'),(33333, 'zheng test', '?', 'male'),(40002, 'test', '', ''),(40003, 'test', '', ''),(40009, 'test', '', ''),(40010, 'test', '', ''),(40011, 'test2', '', ''),(40012, 'test2', '', ''),(40013, 'test', '', ''),(40014, 'test', '', ''),(40015, 'test', '', ''),(50011, 'yuanmy10010', 'Transcation test', ''),(60011, 'yuanmy10010', 'Transcation test', ''),(10015131, 'zhangqiang', '', ''),(10111612, 'xiaowei_update', 'yantai_update', '?'),(10121571, '', '', ''),(10121573, '', '', ''),(10121575, '', '', ''),(10121576, '', '', ''),(10121577, '', '', ''),(10121578, '', '', ''),(10125146, 'yu feng yun', 'haha', ''),(100115131, 'test', '', '');
COMMIT;
BEGIN;
LOCK TABLE "public"."sys_log" IN SHARE MODE;
DELETE FROM "public"."sys_log";
INSERT INTO "public"."sys_log" ("id","username","operation","method","params","ip","create_date") VALUES (9, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[3,4]', '127.0.0.1', '2017-06-15 12:57:11'),(10, 'admin', '删除角色', 'com.tre.controller.SysRoleController.delete()', '[1,2]', '127.0.0.1', '2017-06-15 12:57:17'),(11, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1478833871000,"email":"root@admin.io","mobile":"13555707715","roleIdList":[],"status":1,"userId":1,"username":"admin"}', '127.0.0.1', '2017-06-15 12:57:41'),(12, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1478833871000,"email":"r&d@r&d.io","mobile":"13612345678","roleIdList":[],"status":1,"userId":1,"username":"admin"}', '127.0.0.1', '2017-06-15 12:57:59'),(13, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1478833871000,"email":"melove_java@163.omc","mobile":"13612345678","roleIdList":[],"status":1,"userId":1,"username":"admin"}', '127.0.0.1', '2017-06-15 12:58:30'),(14, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"email":"development@R&D.com","mobile":"1234567890123","roleIdList":[],"status":1,"username":"development"}', '127.0.0.1', '2017-06-15 13:01:45'),(15, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1497502905000,"createUserId":1,"email":"development@R&D.com","mobile":"123456789012","roleIdList":[],"status":1,"userId":2,"username":"development"}', '127.0.0.1', '2017-06-15 13:02:16'),(16, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"email":"testing@R&D.com","mobile":"1234567890123","roleIdList":[],"status":1,"username":"testing"}', '127.0.0.1', '2017-06-15 13:03:05'),(17, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"email":"document@R&D.com","mobile":"1234567890123","roleIdList":[],"status":1,"username":"document"}', '127.0.0.1', '2017-06-15 13:04:07'),(18, 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{"menuIdList":[1,2,15,16,17,3,19,20,21,4,23,24,25,5,29],"remark":"开发人员","roleName":"开发人员"}', '127.0.0.1', '2017-06-15 13:08:50'),(19, 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"remark":"测试人员","roleName":"测试人员"}', '127.0.0.1', '2017-06-15 13:09:10'),(20, 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{"menuIdList":[1,2,15,3,19,4,23],"remark":"文档工程师","roleName":"文档工程师"}', '127.0.0.1', '2017-06-15 13:10:33'),(21, 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"remark":"admin","roleName":"admin"}', '127.0.0.1', '2017-06-15 13:11:36'),(22, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1497237071000,"email":"admin@R&D.com","mobile":"1234567890123","roleIdList":[1],"status":1,"userId":1,"username":"admin"}', '127.0.0.1', '2017-06-15 13:12:34'),(23, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1497503047000,"createUserId":1,"email":"document@R&D.com","mobile":"1234567890123","roleIdList":[4],"status":1,"userId":4,"username":"document"}', '127.0.0.1', '2017-06-15 13:12:55'),(24, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1497502985000,"createUserId":1,"email":"testing@R&D.com","mobile":"1234567890123","roleIdList":[3],"status":1,"userId":3,"username":"testing"}', '127.0.0.1', '2017-06-15 13:13:12'),(25, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1497502905000,"createUserId":1,"email":"development@R&D.com","mobile":"1234567890123","roleIdList":[2],"status":1,"userId":2,"username":"development"}', '127.0.0.1', '2017-06-15 13:13:27'),(26, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"createTime":1497503496000,"createUserId":1,"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"remark":"admin","roleId":1,"roleName":"admin"}', '127.0.0.1', '2017-06-15 13:14:08'),(27, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"createTime":1497503330000,"createUserId":1,"menuIdList":[1,2,15,16,3,19,20,4,23,24,5],"remark":"开发人员","roleId":2,"roleName":"开发人员"}', '127.0.0.1', '2017-06-15 13:14:34'),(28, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"createTime":1497503350000,"createUserId":1,"menuIdList":[1,2,15,16,17,3,19,20,21,4,23,24,25,5,29],"remark":"测试人员","roleId":3,"roleName":"测试人员"}', '127.0.0.1', '2017-06-15 13:14:45'),(29, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"createTime":1497503433000,"createUserId":1,"menuIdList":[1,2,15,3,19,4,23],"remark":"文档工程师","roleId":4,"roleName":"文档工程师"}', '127.0.0.1', '2017-06-15 13:15:07'),(30, 'admin', '修改密码', 'com.tre.controller.SysUserController.password()', '"admin"', '127.0.0.1', '2017-06-15 13:15:29'),(31, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1497503047000,"createUserId":1,"email":"document@R&D.com","mobile":"1234567890123","roleIdList":[4],"status":0,"userId":4,"username":"document"}', '127.0.0.1', '2017-06-15 13:33:13'),(32, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1497503047000,"createUserId":1,"email":"document@R&D.com","mobile":"1234567890123","roleIdList":[4],"status":0,"userId":4,"username":"document"}', '127.0.0.1', '2017-06-15 13:33:19'),(33, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1497503047000,"createUserId":1,"email":"document@R&D.com","mobile":"1234567890123","roleIdList":[4],"status":1,"userId":4,"username":"document"}', '127.0.0.1', '2017-06-15 13:33:21'),(34, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"orderNum":9,"parentId":0,"parentName":"一级菜单","type":1,"url":"sys/generator.html"}', '127.0.0.1', '2017-07-14 10:43:07'),(35, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"name":"自动生成","orderNum":9,"parentId":0,"parentName":"一级菜单","type":1,"url":"sys/generator.html"}', '127.0.0.1', '2017-07-14 10:43:25'),(36, 'admin', '修改菜单', 'com.tre.controller.SysMenuController.update()', '{"menuId":31,"name":"自动生成","orderNum":9,"parentId":1,"parentName":"系统管理","type":1,"url":"sys/generator.html"}', '127.0.0.1', '2017-07-14 10:51:36'),(37, 'admin', '修改菜单', 'com.tre.controller.SysMenuController.update()', '{"menuId":31,"name":"自动生成","orderNum":9,"parentId":1,"parentName":"系统管理","perms":"sys:generator:list,sys:generator:code","type":1,"url":"sys/generator.html"}', '127.0.0.1', '2017-07-14 14:01:24'),(38, 'admin', '修改菜单', 'com.tre.controller.SysMenuController.update()', '{"menuId":31,"name":"自动生成","orderNum":9,"parentId":0,"parentName":"一级菜单","perms":"sys:generator:list,sys:generator:code","type":1,"url":"sys/generator.html"}', '127.0.0.1', '2017-07-14 14:36:31'),(39, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"createTime":1497503330000,"createUserId":1,"menuIdList":[1,2,15,16,17,3,19,20,4,23,24,5],"remark":"开发人员","roleId":2,"roleName":"开发人员"}', '172.17.100.74', '2017-07-27 12:33:21'),(40, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"createTime":1497503330000,"createUserId":1,"menuIdList":[1,2,15,16,17,3,19,20,21,4,23,24,5],"remark":"开发人员","roleId":2,"roleName":"开发人员"}', '172.17.100.74', '2017-07-27 12:54:07'),(41, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"roleId":2,"roleName":"开发人员"}', '172.17.100.74', '2017-07-27 13:00:22'),(42, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"roleId":2,"roleName":"开发人员"}', '172.17.100.74', '2017-07-27 13:19:57'),(43, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92","email":"document@R&D.com","mobile":"1234567890123","status":1,"roleIdList":[4],"createUserId":1,"createTime":1497503047000}', '172.17.100.74', '2017-07-31 10:54:19'),(44, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[31]', '172.17.6.71', '2017-09-06 13:36:19'),(45, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":0,"parentName":"一级菜单","name":"栏目管理","url":"sys/category.html","perms":null,"type":1,"icon":null,"orderNum":2,"open":null,"list":null}', '0:0:0:0:0:0:0:1', '2017-09-06 16:46:23'),(46, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":0,"parentName":"一级菜单","name":"轮播图管理","url":"sys/loop.html","perms":null,"type":1,"icon":null,"orderNum":4,"open":null,"list":null}', '0:0:0:0:0:0:0:1', '2017-09-06 17:10:41'),(47, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"49dc52e6bf2abe5ef6e2bb5b0f1ee2d765b922ae6cc8b95d39dc06c21c848f8c","email":"document@R&D.com","mobile":"1234567890123","status":1,"roleIdList":[4,2,1],"createUserId":1,"createTime":1497503047000}', '0:0:0:0:0:0:0:1', '2017-11-11 15:31:45'),(48, 'admin', '修改密码', 'com.tre.controller.SysUserController.password()', '"123456"', '0:0:0:0:0:0:0:1', '2017-11-11 15:32:30'),(49, 'admin', '修改密码', 'com.tre.controller.SysUserController.password()', '"12345678"', '0:0:0:0:0:0:0:1', '2017-11-11 15:33:03'),(50, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":0,"parentName":"一级菜单","name":"応募対象者一覧","url":"sys/applicantList.html","perms":null,"type":1,"icon":null,"orderNum":1,"open":null,"list":null}', '0:0:0:0:0:0:0:1', '2017-11-13 14:26:23'),(51, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"9ebf7eb9f32c21ab2858173c447f2884d9a4b243235ae92b86412e6f6253fe44","email":"document@R&D.com","mobile":"1234567890123","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '0:0:0:0:0:0:0:1', '2017-11-14 10:32:15'),(52, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[34]', '0:0:0:0:0:0:0:1', '2017-11-16 13:01:38'),(53, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[32]', '0:0:0:0:0:0:0:1', '2017-11-16 13:01:46'),(54, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[33]', '0:0:0:0:0:0:0:1', '2017-11-16 13:01:51'),(55, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"34309d9fb29fef1af3f87cff7d29ee6723be339554b709d0f190563edeea4229","email":"document@R&D.com","mobile":"12345678901230","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '0:0:0:0:0:0:0:1', '2017-11-16 17:10:44'),(56, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":0,"parentName":"一级菜单","name":null,"url":null,"perms":null,"type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '127.0.0.1', '2017-11-17 10:11:31'),(57, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"de50ba0d760db194db3c8a04b8404f9d37461c1443aebc33a4f80c625823d62f","email":"document@R&D.com","mobile":"123456789012","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '0:0:0:0:0:0:0:1', '2017-11-20 09:55:22'),(58, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"6798f17d54fce33d3cbe2dcc60db7313a0add56d5945172a2ce48314b604b355","email":"document@R&D.com","mobile":"1234567890120","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '0:0:0:0:0:0:0:1', '2017-11-20 10:13:35'),(59, 'admin', 'Save', 'com.tre.controller.SysMenuController.save()', '{"name":"自动生成","orderNum":0,"parentId":0,"parentName":"一级菜单","type":1,"url":"sys/generator.js"}', '127.0.0.1', '2017-12-20 16:31:02'),(60, 'admin', '修改菜单', 'com.tre.controller.SysMenuController.update()', '{"menuId":30,"name":"自动生成","orderNum":0,"parentId":0,"parentName":"一级菜单","type":1,"url":"sys/generator.html"}', '127.0.0.1', '2017-12-20 16:31:21'),(61, 'admin', '修改菜单', 'com.tre.controller.SysMenuController.update()', '{"menuId":30,"name":"自动生成","orderNum":0,"parentId":0,"parentName":"一级菜单","perms":"sys:generator:code","type":1,"url":"sys/generator.html"}', '127.0.0.1', '2017-12-20 16:36:54'),(62, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"email":"123","mobile":"123","roleIdList":[],"status":1,"username":"test"}', '127.0.0.1', '2017-12-21 09:18:12'),(63, 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{"menuIdList":[30],"remark":"gencode","roleName":"gencode"}', '127.0.0.1', '2017-12-21 09:18:35'),(64, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[5]', '127.0.0.1', '2017-12-21 09:18:47'),(65, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"email":"gencode","mobile":"gencode","roleIdList":[5],"status":1,"username":"gencode"}', '127.0.0.1', '2017-12-21 09:18:58'),(66, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"email":"gencode","mobile":"gencode","roleIdList":[5,4],"status":1,"username":"gencode"}', '127.0.0.1', '2017-12-21 09:19:11'),(67, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"email":"gencode","mobile":"gencode","roleIdList":[],"status":1,"username":"gencode"}', '127.0.0.1', '2017-12-21 09:19:19'),(68, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1513819159000,"createUserId":1,"email":"gencode","mobile":"gencode","roleIdList":[5],"status":1,"userId":8,"username":"gencode"}', '127.0.0.1', '2017-12-21 09:19:25'),(69, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"createTime":1497502985000,"createUserId":1,"email":"testing@R&D.com","mobile":"1234567890123","roleIdList":[3,5],"status":1,"userId":3,"username":"testing"}', '127.0.0.1', '2017-12-21 09:19:57'),(70, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":8,"username":"gencode","password":"c8d838739198a5c45b90dd8d52b1f235135fbbfa513400181bde96a399052030","email":"gencode","mobile":"gencode","status":1,"roleIdList":[2],"createUserId":1,"createTime":1513819159000}', '0:0:0:0:0:0:0:1', '2018-03-22 14:46:07'),(1, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"123456","email":"document@R&D.com","mobile":"1234567890120","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '127.0.0.1', '2018-05-24 14:13:36.041'),(2, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"123456","email":"document@R&D.com","mobile":"1234567890120","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '127.0.0.1', '2018-05-24 14:14:09.912'),(5, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"123456","email":"document@R&D.com","mobile":"1234567890120","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '127.0.0.1', '2018-05-24 14:14:28.951'),(8, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92","email":"document@R&D.com","mobile":"1234567890120","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '127.0.0.1', '2018-05-24 14:15:11.445'),(71, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92","email":"document@R&D.com","mobile":"1234567890120","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '127.0.0.1', '2018-05-24 14:24:23.035'),(72, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92","email":"document@R&D.com","mobile":"1234567890120","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '127.0.0.1', '2018-05-24 14:27:05.409'),(73, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"49dc52e6bf2abe5ef6e2bb5b0f1ee2d765b922ae6cc8b95d39dc06c21c848f8c","email":"document@R&D.com","mobile":"1234567890120","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '127.0.0.1', '2018-05-24 14:27:12.429'),(74, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"123456","email":"document@R&D.com","mobile":"1234567890120","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '127.0.0.1', '2018-05-24 14:27:20.162'),(75, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"userId":null,"username":"zhu","password":"123","email":"123","mobile":"123","status":1,"roleIdList":[1],"createUserId":null,"createTime":null}', '127.0.0.1', '2018-05-24 14:28:06.066'),(76, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"userId":null,"username":"zhu","password":"123","email":"123","mobile":"123","status":1,"roleIdList":[1],"createUserId":null,"createTime":null}', '127.0.0.1', '2018-05-24 14:30:45.862'),(77, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"userId":null,"username":"zym","password":"123","email":"123","mobile":"123","status":1,"roleIdList":[1],"createUserId":null,"createTime":null}', '127.0.0.1', '2018-05-24 14:32:17.047'),(78, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":9,"username":"zym","password":"123456","email":"123","mobile":"","status":1,"roleIdList":[1],"createUserId":1,"createTime":1527143537217}', '127.0.0.1', '2018-05-24 14:32:30.767'),(79, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[9]', '127.0.0.1', '2018-05-24 14:33:10.127'),(80, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"roleId":1,"roleName":"admin","remark":"admin","createUserId":1,"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"createTime":1497503496000}', '127.0.0.1', '2018-05-24 14:33:46.601'),(81, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"roleId":1,"roleName":"admin","remark":"admin","createUserId":1,"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"createTime":1497503496000}', '127.0.0.1', '2018-05-24 14:35:38.55'),(82, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"roleId":1,"roleName":"admin","remark":"admin","createUserId":1,"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,5,29],"createTime":1497503496000}', '127.0.0.1', '2018-05-24 14:35:48.538'),(83, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"roleId":1,"roleName":"admin","remark":"admin","createUserId":1,"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"createTime":1497503496000}', '127.0.0.1', '2018-05-24 14:35:54.275'),(84, 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{"roleId":null,"roleName":"新增角色","remark":"12321","createUserId":null,"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"createTime":null}', '127.0.0.1', '2018-05-24 14:36:20.163'),(85, 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{"roleId":null,"roleName":"新增角色","remark":"12321","createUserId":null,"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"createTime":null}', '127.0.0.1', '2018-05-24 14:37:29.44'),(86, 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{"roleId":null,"roleName":"ddd","remark":"ddd","createUserId":null,"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"createTime":null}', '127.0.0.1', '2018-05-24 14:38:32.568'),(87, 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{"roleId":null,"roleName":"ddd","remark":"ddd","createUserId":null,"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"createTime":null}', '127.0.0.1', '2018-05-24 14:39:22.849'),(88, 'admin', '删除角色', 'com.tre.controller.SysRoleController.delete()', '[7]', '127.0.0.1', '2018-05-24 14:39:26.973'),(89, 'admin', '修改菜单', 'com.tre.controller.SysMenuController.update()', '{"menuId":17,"parentId":2,"parentName":"管理员列表","name":"修改","url":"","perms":"sys:user:update,sys:role:select","type":2,"icon":"","orderNum":8,"open":null,"list":null}', '127.0.0.1', '2018-05-24 14:39:44.342'),(90, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":0,"parentName":"一级菜单","name":"123","url":"123","perms":"123","type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '127.0.0.1', '2018-05-24 14:40:22.597'),(91, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":0,"parentName":"一级菜单","name":"123","url":"123","perms":"123","type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '127.0.0.1', '2018-05-24 14:41:14.868'),(92, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":0,"parentName":"一级菜单","name":"123","url":"123","perms":"123","type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '127.0.0.1', '2018-05-24 14:42:41.923'),(93, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[30]', '127.0.0.1', '2018-05-24 14:42:51.128'),(94, 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{"roleId":1,"roleName":"admin","remark":"admin","createUserId":1,"menuIdList":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],"createTime":1497503496000}', '127.0.0.1', '2018-05-24 14:43:40.92'),(95, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":8,"username":"gencode","password":"501f3d1c65afd80146368d92513ecfd8a241a090fa5f88db6381c4080a4be171","email":"gencode","mobile":"gencode","status":1,"roleIdList":[2,4,3],"createUserId":1,"createTime":1513819159000}', '0:0:0:0:0:0:0:1', '2018-05-30 14:52:23.492'),(96, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":1,"username":"admin","password":"8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92","email":"admin@R&D.com","mobile":"1234567890123","status":1,"roleIdList":[1,3,2],"createUserId":null,"createTime":1497237071000}', '0:0:0:0:0:0:0:1', '2018-05-30 14:52:47.794'),(1027802319469780993, NULL, NULL, 'com.tre.controller.SecurityController.test()', NULL, '172.17.100.74', '2018-08-10 14:22:23.262'),(97, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"userId":null,"username":null,"password":null,"email":null,"mobile":null,"status":1,"roleIdList":[],"createUserId":null,"createTime":null}', '0:0:0:0:0:0:0:1', '2018-06-26 09:16:50.958'),(98, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"userId":null,"username":null,"password":null,"email":null,"mobile":null,"status":1,"roleIdList":[],"createUserId":null,"createTime":null}', '0:0:0:0:0:0:0:1', '2018-06-26 09:16:51.936'),(99, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"userId":null,"username":"test","password":"test","email":"test","mobile":null,"status":1,"roleIdList":[1],"createUserId":null,"createTime":null}', '0:0:0:0:0:0:0:1', '2018-06-26 09:17:02.082'),(100, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":10,"username":"test","password":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","email":"test","mobile":null,"status":1,"roleIdList":[1,2],"createUserId":1,"createTime":1529975822223}', '0:0:0:0:0:0:0:1', '2018-06-26 09:17:23.202'),(101, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"userId":null,"username":null,"password":null,"email":null,"mobile":null,"status":1,"roleIdList":[],"createUserId":null,"createTime":null}', '0:0:0:0:0:0:0:1', '2018-06-26 09:40:40.456'),(102, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:40:53.136'),(103, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:40:54.745'),(104, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:40:55.325'),(105, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:40:55.543'),(106, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:40:55.759'),(107, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:40:55.965'),(108, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:40:56.206'),(109, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:41:31.783'),(110, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10,8]', '0:0:0:0:0:0:0:1', '2018-06-26 09:44:21.183'),(111, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:55:04.346'),(112, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:55:10.025'),(113, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:56:25.522'),(114, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 09:56:41.657'),(115, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 10:02:36.336'),(116, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 10:12:26.551'),(117, 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[10]', '0:0:0:0:0:0:0:1', '2018-06-26 10:18:17.294'),(1011442441557987329, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '0:0:0:0:0:0:0:1', '2018-06-26 10:54:04.217'),(1011530644965036033, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '0:0:0:0:0:0:0:1', '2018-06-26 16:44:23.271'),(118, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":1,"parentName":"系统管理","name":"人员列表","url":null,"perms":null,"type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '0:0:0:0:0:0:0:1', '2018-06-27 08:48:44.534'),(119, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":1,"parentName":"系统管理","name":"人员列表","url":null,"perms":null,"type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '0:0:0:0:0:0:0:1', '2018-06-27 08:48:50.238'),(120, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":1,"parentName":"系统管理","name":"人员列表","url":null,"perms":null,"type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '0:0:0:0:0:0:0:1', '2018-06-27 08:48:51.165'),(121, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":1,"parentName":"系统管理","name":"人员列表","url":null,"perms":null,"type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '0:0:0:0:0:0:0:1', '2018-06-27 08:48:51.349'),(122, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":1,"parentName":"系统管理","name":"人员列表","url":null,"perms":null,"type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '0:0:0:0:0:0:0:1', '2018-06-27 08:48:59.646'),(123, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":1,"parentName":"系统管理","name":"人员管理","url":"sys/user.html","perms":null,"type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '0:0:0:0:0:0:0:1', '2018-06-27 08:49:37.654'),(124, 'admin', '修改菜单', 'com.tre.controller.SysMenuController.update()', '{"menuId":36,"parentId":1,"parentName":"系统管理","name":"人员管理","url":"sys/userlist.html","perms":null,"type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '0:0:0:0:0:0:0:1', '2018-06-27 08:50:54.485'),(125, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":4,"username":"document","password":"8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92","email":"document@R&D.com","mobile":"1234567890120","status":1,"roleIdList":[4,2],"createUserId":1,"createTime":1497503047000}', '0:0:0:0:0:0:0:1', '2018-07-05 09:28:07.523'),(126, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 10:22:14.596'),(127, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 10:22:15.675'),(128, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 10:22:16.147'),(129, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 10:22:16.642'),(130, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 10:22:19.939'),(131, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 10:22:20.417'),(132, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 10:22:20.601'),(133, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 10:22:23.953'),(134, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 10:28:13.846'),(135, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 10:38:23.545'),(136, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[36]', '0:0:0:0:0:0:0:1', '2018-08-06 11:00:28.744'),(137, 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{"userId":null,"username":"chu","password":"123456","email":null,"mobile":null,"status":1,"roleIdList":[1],"createUserId":null,"createTime":null}', '0:0:0:0:0:0:0:1', '2018-08-06 13:17:01.198'),(1027801711597670401, NULL, NULL, 'com.tre.controller.SecurityController.test()', NULL, '172.17.100.74', '2018-08-10 14:19:58.195'),(1027802292986945538, NULL, NULL, 'com.tre.controller.SecurityController.test()', NULL, '172.17.100.74', '2018-08-10 14:22:16.824'),(1027815129650147330, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-10 15:13:17.29'),(1031701906826948609, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 08:37:57.131'),(1031701938884014082, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 08:38:04.98'),(1031711863584550914, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 09:17:31.057'),(1031712210147307521, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 09:18:53.805'),(1031716355537334273, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 09:35:22.138'),(1031716510172934146, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 09:35:59.046'),(1031716539742777345, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 09:36:06.097'),(1031716560915623937, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 09:36:11.143'),(1031716595556380674, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 09:36:19.404'),(1031716607069745154, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 09:36:22.147'),(1031767348597493762, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 04:57:59.685'),(1031767423885250562, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 04:58:17.819'),(1031781184335515649, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:52:58.374'),(1031781197358829569, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:01.672'),(1031781201083371522, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:02.561'),(1031781205655162882, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:03.651'),(1031781208549232641, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:04.34'),(1031781211527188481, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:05.049'),(1031781214064742401, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:05.657'),(1031781216447107073, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:06.223'),(1031781219399897089, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:06.928'),(1031781221463494658, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:07.421'),(1031781223971688450, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:08.019'),(1031781226668625922, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:08.661'),(1031781229306843137, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:09.29'),(1031781231546601473, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 05:53:09.824'),(1031809986239401985, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 07:47:25.2'),(1031813986632339458, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 08:03:19.122'),(1031814018475495426, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 08:03:26.836'),(1031814023403802626, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 08:03:28.013'),(1031818493705588738, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 08:21:13.778'),(1031821779141660674, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 08:34:17.08'),(1031821782585184258, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 08:34:17.944'),(1031821785068212226, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-08-21 08:34:18.537'),(138, 'admin', '修改密码', 'com.tre.controller.SysUserController.password()', '"123456"', '0:0:0:0:0:0:0:1', '2018-08-27 14:22:18.752'),(139, 'admin', '修改密码', 'com.tre.controller.SysUserController.password()', '"123abc"', '0:0:0:0:0:0:0:1', '2018-08-27 14:23:15.171'),(140, 'admin', '保存菜单', 'com.tre.controller.SysMenuController.save()', '{"menuId":null,"parentId":0,"parentName":"一级菜单","name":"バンドルリスト保守","url":"bundle.html","perms":null,"type":1,"icon":null,"orderNum":0,"open":null,"list":null}', '127.0.0.1', '2018-08-27 16:52:53.701'),(141, 'admin', '删除菜单', 'com.tre.controller.SysMenuController.delete()', '[42]', '127.0.0.1', '2018-08-28 10:49:04.7'),(1036441261233348610, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.76', '2018-09-03 10:30:27.327'),(142, 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{"userId":1,"username":"admin","password":"8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92","email":"admin@R&D.com","mobile":"1234567890123","status":1,"roleIdList":[1,3,2],"createUserId":null,"createTime":1497237071000}', '127.0.0.1', '2018-09-04 16:22:46.751'),(1039795615689330690, NULL, NULL, 'com.tre.controller.DBStockApplyController.test()', 'null', '172.17.100.62', '2018-09-12 16:39:27.736'),(1039796270181109761, NULL, NULL, 'com.tre.controller.DBStockApplyController.test()', 'null', '172.17.100.62', '2018-09-12 16:42:03.914'),(1039796855672352770, NULL, NULL, 'com.tre.controller.DBStockApplyController.test()', 'null', '172.17.100.62', '2018-09-12 16:44:23.417'),(1039797297273851906, NULL, NULL, 'com.tre.controller.DBStockApplyController.test()', 'null', '172.17.100.62', '2018-09-12 16:46:08.693'),(1039797401800101890, NULL, NULL, 'com.tre.controller.DBStockApplyController.test()', 'null', '172.17.100.62', '2018-09-12 16:46:33.746'),(1039799422116646914, NULL, NULL, 'com.tre.controller.DBStockApplyController.test()', 'null', '172.17.100.62', '2018-09-12 16:54:35.298'),(1039799569957474306, NULL, NULL, 'com.tre.controller.DBStockApplyController.test()', 'null', '172.17.100.62', '2018-09-12 16:55:10.675'),(1039799676127891457, NULL, NULL, 'com.tre.controller.DBStockApplyController.test()', '"101"', '172.17.100.62', '2018-09-12 16:55:35.989'),(1039800307756519426, NULL, NULL, 'com.tre.controller.DBStockApplyController.test()', '"101"', '172.17.100.62', '2018-09-12 16:58:06.547'),(1040053187724201985, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 09:42:57.662'),(1040054419113238529, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 09:47:51.237'),(1040055403059208194, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 09:51:45.846'),(1040056451979116546, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 09:55:55.931'),(1040056708662149122, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 09:56:57.122'),(1040057553856348161, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 10:00:18.63'),(1040057690800373761, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 10:00:51.479'),(1040058045516857346, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 10:02:15.859'),(1040059741911470081, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 10:09:00.286'),(1040060200344702977, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 10:10:49.526'),(1040062216919945217, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 10:18:50.367'),(1040062501969039361, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 10:19:58.359'),(1040126155590557697, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 14:32:54.521'),(1040126564673609730, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 14:34:32.256'),(1040126880831856641, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 14:35:47.464'),(1040132870830682113, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 14:59:35.551'),(1040133829375893506, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 15:03:23.84'),(1040138740599713794, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 15:22:55.019'),(1040146322664026113, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 15:53:02.756'),(1040169898041491458, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-13 17:26:43.594'),(1040410112999641090, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '0:0:0:0:0:0:0:1', '2018-09-14 09:21:15.308'),(1040410223532134401, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 09:21:41.834'),(1040433262000963585, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 10:53:14.487'),(1040433279017254914, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 10:53:18.691'),(1040434398388826113, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 10:57:45.382'),(1040442408922263553, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 11:29:35.395'),(1040442852033806338, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 11:31:20.92'),(1040442864776101889, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 11:31:24.112'),(1040443046737592322, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 11:32:07.501'),(1040443747828080641, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 11:34:54.506'),(1040458822186037250, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 12:34:48.483'),(1040470794239590401, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 13:22:22.813'),(1040470818205843457, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 13:22:28.73'),(1040473105938640897, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 13:31:33.984'),(1040475935671959554, NULL, NULL, 'com.tre.controller.HelloWorld.reqHelloWord()', NULL, '172.17.100.74', '2018-09-14 13:42:48.644');
COMMIT;
BEGIN;
LOCK TABLE "public"."sys_menu" IN SHARE MODE;
DELETE FROM "public"."sys_menu";
INSERT INTO "public"."sys_menu" ("menu_id","parent_id","name","url","perms","type","icon","order_num") VALUES (1, 0, '系统管理', '', '', 0, 'fa fa-cog', 0),(2, 1, '管理员列表', 'sys/user.html', '', 1, 'fa fa-user', 1),(3, 1, '角色管理', 'sys/role.html', '', 1, 'fa fa-user-secret', 2),(4, 1, '菜单管理', 'sys/menu.html', '', 1, 'fa fa-th-list', 3),(5, 1, 'SQL监控', 'druid/sql.html', '', 1, 'fa fa-bug', 4),(15, 2, '查看', '', 'sys:user:list,sys:user:info', 2, '', 6),(16, 2, '新增', '', 'sys:user:save,sys:role:select', 2, '', 7),(18, 2, '删除', '', 'sys:user:delete', 2, '', 9),(19, 3, '查看', '', 'sys:role:list,sys:role:info', 2, '', 10),(20, 3, '新增', '', 'sys:role:save,sys:menu:perms', 2, '', 11),(21, 3, '修改', '', 'sys:role:update,sys:menu:perms', 2, '', 12),(22, 3, '删除', '', 'sys:role:delete', 2, '', 13),(23, 4, '查看', '', 'sys:menu:list,sys:menu:info', 2, '', 14),(24, 4, '新增', '', 'sys:menu:save,sys:menu:select', 2, '', 15),(25, 4, '修改', '', 'sys:menu:update,sys:menu:select', 2, '', 16),(26, 4, '删除', '', 'sys:menu:delete', 2, '', 17),(29, 1, '系统日志', 'sys/log.html', 'sys:log:list', 1, 'fa fa-file-text-o', 5),(17, 2, '修改', '', 'sys:user:update,sys:role:select', 2, '', 8);
COMMIT;
BEGIN;
LOCK TABLE "public"."sys_menu_test" IN SHARE MODE;
DELETE FROM "public"."sys_menu_test";
INSERT INTO "public"."sys_menu_test" ("menu_id","parent_id","name","url","perms","type","icon","order_num") VALUES (1, 0, '系统管理', '', '', 0, 'fa fa-cog', 0),(2, 1, '管理员列表', 'sys/user.html', '', 1, 'fa fa-user', 1),(3, 1, '角色管理', 'sys/role.html', '', 1, 'fa fa-user-secret', 2),(4, 1, '菜单管理', 'sys/menu.html', '', 1, 'fa fa-th-list', 3),(5, 1, 'SQL监控', 'druid/sql.html', '', 1, 'fa fa-bug', 4),(15, 2, '查看', '', 'sys:user:list,sys:user:info', 2, '', 6),(16, 2, '新增', '', 'sys:user:save,sys:role:select', 2, '', 7),(17, 2, '修改', '', 'sys:user:update,sys:role:select', 2, '', 8),(18, 2, '删除', '', 'sys:user:delete', 2, '', 9),(19, 3, '查看', '', 'sys:role:list,sys:role:info', 2, '', 10),(20, 3, '新增', '', 'sys:role:save,sys:menu:perms', 2, '', 11),(21, 3, '修改', '', 'sys:role:update,sys:menu:perms', 2, '', 12),(22, 3, '删除', '', 'sys:role:delete', 2, '', 13),(23, 4, '查看', '', 'sys:menu:list,sys:menu:info', 2, '', 14),(24, 4, '新增', '', 'sys:menu:save,sys:menu:select', 2, '', 15),(25, 4, '修改', '', 'sys:menu:update,sys:menu:select', 2, '', 16),(26, 4, '删除', '', 'sys:menu:delete', 2, '', 17),(29, 1, '系统日志', 'sys/log.html', 'sys:log:list', 1, 'fa fa-file-text-o', 5);
COMMIT;
BEGIN;
LOCK TABLE "public"."sys_role" IN SHARE MODE;
DELETE FROM "public"."sys_role";
INSERT INTO "public"."sys_role" ("role_id","role_name","remark","create_user_id","create_time") VALUES (2, '开发人员', '开发人员', 1, '2017-06-15 13:08:50'),(3, '测试人员', '测试人员', 1, '2017-06-15 13:09:10'),(4, '文档工程师', '文档工程师', 1, '2017-06-15 13:10:33'),(5, 'gencode', 'gencode', 1, '2017-12-21 09:18:36'),(1, 'admin', 'admin', 1, '2017-06-15 13:11:36');
COMMIT;
BEGIN;
LOCK TABLE "public"."sys_role_menu" IN SHARE MODE;
DELETE FROM "public"."sys_role_menu";
INSERT INTO "public"."sys_role_menu" ("id","role_id","menu_id") VALUES (121, 6, 1),(122, 6, 2),(123, 6, 15),(124, 6, 3),(125, 6, 19),(126, 6, 4),(127, 6, 23),(15834, 1, 1),(16057, 1, 2),(16280, 1, 15),(16503, 1, 16),(16726, 1, 17),(16949, 1, 18),(17172, 1, 3),(17395, 1, 19),(17618, 1, 20),(17841, 1, 21),(18064, 1, 22),(18287, 1, 4),(18510, 1, 23),(18733, 1, 24),(18956, 1, 25),(19179, 1, 26),(19402, 1, 5),(19625, 1, 29),(175, 3, 1),(176, 3, 2),(177, 3, 15),(178, 3, 16),(179, 3, 17),(180, 3, 3),(181, 3, 19),(182, 3, 20),(183, 3, 21),(184, 3, 4),(185, 3, 23),(186, 3, 24),(187, 3, 25),(188, 3, 5),(189, 3, 29),(190, 4, 1),(191, 4, 2),(192, 4, 15),(193, 4, 3),(194, 4, 19),(195, 4, 4),(196, 4, 23),(209, 2, 1),(210, 2, 2),(211, 2, 15),(212, 2, 16),(213, 2, 17),(214, 2, 3),(215, 2, 19),(216, 2, 20),(217, 2, 21),(218, 2, 4),(219, 2, 23),(220, 2, 24),(221, 2, 5),(222, 5, 30);
COMMIT;
BEGIN;
LOCK TABLE "public"."sys_user" IN SHARE MODE;
DELETE FROM "public"."sys_user";
INSERT INTO "public"."sys_user" ("user_id","username","password","email","mobile","status","create_user_id","create_time") VALUES (2, 'development', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'development@R&D.com', '1234567890123', 1, 1, '2017-06-15 13:01:45'),(3, 'testing', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'testing@R&D.com', '1234567890123', 1, 1, '2017-06-15 13:03:05'),(8, 'gencode', '052b9a40e9da7d73453e408a3dcb9064a9c100f67c30587fb952f3e6576647a9', 'gencode', 'gencode', 1, 1, '2017-12-21 09:19:19'),(4, 'document', '49dc52e6bf2abe5ef6e2bb5b0f1ee2d765b922ae6cc8b95d39dc06c21c848f8c', 'document@R&D.com', '1234567890120', 1, 1, '2017-06-15 13:04:07'),(11, 'chu', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', NULL, NULL, 1, 1, '2018-08-06 13:17:01.465'),(1, 'admin', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'admin@R&D.com', '1234567890123', 1, NULL, '2017-06-12 11:11:11');
COMMIT;
BEGIN;
LOCK TABLE "public"."sys_user_role" IN SHARE MODE;
DELETE FROM "public"."sys_user_role";
INSERT INTO "public"."sys_user_role" ("id","user_id","role_id") VALUES (9, 3, 3),(35, 8, 2),(36, 8, 4),(37, 8, 3),(42, 10, 1),(43, 10, 2),(44, 4, 4),(45, 4, 2),(46, 11, 1),(47, 1, 1),(48, 1, 3),(49, 1, 2);
COMMIT;
BEGIN;
LOCK TABLE "public"."t_d_book" IN SHARE MODE;
DELETE FROM "public"."t_d_book";
INSERT INTO "public"."t_d_book" ("id","name","groupid","comment","image","lendtoflg","lendtouserid","lendtoStartTime","lendtoEndTime","buyTime") VALUES ('084194948be04ed2a746dd1b597453af', 'Java中级编程', 2, '2017 year gouru', '', NULL, NULL, NULL, NULL, NULL),('0866900c0f5d42d4bbc336c36951bade', 'Java中级编程', 2, '2017 year gouru', '', NULL, NULL, NULL, NULL, NULL),('1', 'JAVAコーア', 3, '基于Mapper接口的数据更新', 'test', 1, 10058113, '2016-05-18', '2016-06-01', '2016-05-18'),('16', 'Spring Boot', 2, '2017 year gouru', '', NULL, NULL, NULL, NULL, NULL),('17', 'Spring Boot', 2, '2017 year gouru', '', NULL, NULL, NULL, NULL, NULL),('18adb30eb76d4fb88153fce04339bf41', 'Java中级编程', 2, '2017 year gouru', '', NULL, NULL, NULL, NULL, NULL),('359490ea35cc434393eb32ae2d9323c9', 'Java中级编程', 2, '2017 year gouru', '', NULL, NULL, NULL, NULL, NULL),('38', 'Spring Boot', 2, '2017 year gouru', '', NULL, NULL, NULL, NULL, NULL),('44dd277205fa4f0c88708c48fbd69d88', 'Transcation test', 4, '', '', NULL, NULL, NULL, NULL, NULL),('59f9c410ceb34e8089b2a6b1db8f544c', 'Transcation test', 4, '', '', NULL, NULL, NULL, NULL, NULL),('66813e4dd1fe4e33a7cb358b71c22a2f', 'Transcation test', 4, '', '', NULL, NULL, NULL, NULL, NULL),('672251d0f45d453cb0c9f47f27ba8e3e', 'Java中级编程', 2, '2017 year gouru', '', NULL, NULL, NULL, NULL, NULL),('67bc086dd03f4d98b897290b3d8838a9', 'Java中级编程', 3, '基于updateById数据更新', '', NULL, NULL, NULL, NULL, NULL),('7df4bdb9a0244190b035c0b7f091ec9b', 'Java中级编程', 2, '2017 year gouru', '', NULL, NULL, NULL, NULL, NULL),('85d45e6020f749b99da01615a464aca5', 'Java中级编程', 2, '基于ActiveRecord的数据插入', '', NULL, NULL, NULL, NULL, NULL),('95c9f14a671043b48b8418de82dd6daa', 'Java中级编程', 2, '基于Mapper接口方法的数据插入', '', NULL, NULL, NULL, NULL, NULL),('9c9f66b2d1d54e25950da1747dfe6a79', 'Java中级编程', 2, '2017 year gouru', '', NULL, NULL, NULL, NULL, NULL),('9d76feb246884e8c8f90adfec02410fb', 'Java中级编程', 2, '基于Service接口方法的数据插入', '', NULL, NULL, NULL, NULL, NULL),('b39c2c4bc08c4b6a8ae955681ef849ae', 'Transcation test', 4, '', '', NULL, NULL, NULL, NULL, NULL),('f5a75caffdc14f75964126dd24761641', 'Transcation test', 4, '', '', NULL, NULL, NULL, NULL, NULL);
COMMIT;
BEGIN;
LOCK TABLE "public"."t_resource" IN SHARE MODE;
DELETE FROM "public"."t_resource";
INSERT INTO "public"."t_resource" ("id","name","permission","url") VALUES (1, '系统管理', 'admin:*', '/admin/**'),(2, '用户管理', 'user:*', '/admin/user/**'),(3, '用户添加', 'user:add', '/admin/user/add'),(4, '用户删除', 'user:delete', '/admin/user/delete'),(5, '用户修改', 'user:update', '/admin/user/update'),(6, '用户查询', 'user:list', '/admin/user/list'),(7, '用户资源查询', 'user:resources:*', '/admin/user/resources/*'),(8, '角色管理', 'role:*', '/admin/role/**'),(9, '角色添加', 'role:add', '/admin/role/add'),(10, '角色删除', 'role:delete', '/admin/role/delete'),(11, '角色修改', 'role:update', '/admin/role/update'),(12, '角色查询', 'role:list', '/admin/role/list'),(13, '角色资源查询', 'role:resources:*', '/admin/role/resources/*'),(14, '资源管理', 'resource:*', '/admin/resource/**'),(15, '资源增加', 'resource:add', '/admin/resource/add'),(16, '资源删除', 'resource:delete', '/admin/resource/delete'),(17, '资源修改', 'resource:update', '/admin/resource/update'),(18, '资源查询', 'resource:list', '/admin/resource/list');
COMMIT;
BEGIN;
LOCK TABLE "public"."t_role" IN SHARE MODE;
DELETE FROM "public"."t_role";
INSERT INTO "public"."t_role" ("id","name","sn") VALUES (1, '管理员', 'admin'),(2, '开发工程师', 'development'),(3, '测试工程师', 'test'),(4, '文档工程师', 'doc');
COMMIT;
BEGIN;
LOCK TABLE "public"."test" IN SHARE MODE;
DELETE FROM "public"."test";
INSERT INTO "public"."test" ("id","name") VALUES (1, 'asdasdas'),(2, 'asdsadsad'),(3, 'vxcvxcv');
COMMIT;
BEGIN;
LOCK TABLE "public"."test_user" IN SHARE MODE;
DELETE FROM "public"."test_user";
INSERT INTO "public"."test_user" ("id","name","age") VALUES ('885317679211147264', 'aaaa', 2),('885317961055821824', 'aaaa', 2),('885318261816741888', 'aaaa', 2),('885318443442692096', 'aaaa', 2),('885319169644490752', 'aaaa', 2);
COMMIT;
ALTER TABLE "public"."category" ADD CONSTRAINT "pk_category" PRIMARY KEY ("CId");
ALTER TABLE "public"."chen10121578" ADD CONSTRAINT "pk_chen10121578" PRIMARY KEY ("id");
ALTER TABLE "public"."frameblod" ADD CONSTRAINT "pk_frameblod" PRIMARY KEY ("frameID");
ALTER TABLE "public"."personnel" ADD CONSTRAINT "pk_personnel" PRIMARY KEY ("userID");
ALTER TABLE "public"."product" ADD CONSTRAINT "pk_product" PRIMARY KEY ("PId");
CREATE INDEX "productcat_product" ON "public"."product" USING btree (
  "PcategoryId" "pg_catalog"."int8_ops" ASC NULLS LAST
);
CREATE INDEX "productname_product" ON "public"."product" USING btree (
  "PName" COLLATE "pg_catalog"."default" "pg_catalog"."text_ops" ASC NULLS LAST
);
ALTER TABLE "public"."student_10125146" ADD CONSTRAINT "pk_student_10125146" PRIMARY KEY ("sno");
ALTER TABLE "public"."student" ADD CONSTRAINT "pk_student" PRIMARY KEY ("sno");
ALTER TABLE "public"."sys_log" ADD CONSTRAINT "pk_sys_log" PRIMARY KEY ("id");
ALTER TABLE "public"."sys_menu" ADD CONSTRAINT "pk_sys_menu" PRIMARY KEY ("menu_id");
ALTER TABLE "public"."sys_menu_test" ADD CONSTRAINT "pk_sys_menu_test" PRIMARY KEY ("menu_id");
ALTER TABLE "public"."sys_role" ADD CONSTRAINT "pk_sys_role" PRIMARY KEY ("role_id");
ALTER TABLE "public"."sys_role_menu" ADD CONSTRAINT "pk_sys_role_menu" PRIMARY KEY ("id");
ALTER TABLE "public"."sys_user" ADD CONSTRAINT "pk_sys_user" PRIMARY KEY ("user_id");
CREATE UNIQUE INDEX "username_sys_user" ON "public"."sys_user" USING btree (
  "username" COLLATE "pg_catalog"."default" "pg_catalog"."text_ops" ASC NULLS LAST
);
ALTER TABLE "public"."sys_user_role" ADD CONSTRAINT "pk_sys_user_role" PRIMARY KEY ("id");
ALTER TABLE "public"."t_d_book" ADD CONSTRAINT "pk_t_d_book" PRIMARY KEY ("id");
ALTER TABLE "public"."t_resource" ADD CONSTRAINT "pk_t_resource" PRIMARY KEY ("id");
ALTER TABLE "public"."t_role" ADD CONSTRAINT "pk_t_role" PRIMARY KEY ("id");
ALTER TABLE "public"."test" ADD CONSTRAINT "pk_test" PRIMARY KEY ("id");
ALTER TABLE "public"."test_user" ADD CONSTRAINT "pk_test_user" PRIMARY KEY ("id");
SELECT setval('"public"."event_id_seq"', 143, true);
ALTER SEQUENCE "public"."event_id_seq" OWNER TO "postgres";
SELECT setval('"public"."event_id_sys_menu"', 48, true);
ALTER SEQUENCE "public"."event_id_sys_menu" OWNER TO "postgres";
SELECT setval('"public"."event_id_sys_role"', 8, true);
ALTER SEQUENCE "public"."event_id_sys_role" OWNER TO "postgres";
SELECT setval('"public"."event_id_sys_role_menu"', 19848, true);
ALTER SEQUENCE "public"."event_id_sys_role_menu" OWNER TO "postgres";
SELECT setval('"public"."event_id_sys_user"', 12, true);
ALTER SEQUENCE "public"."event_id_sys_user" OWNER TO "postgres";
SELECT setval('"public"."event_id_sys_user_role"', 50, true);
ALTER SEQUENCE "public"."event_id_sys_user_role" OWNER TO "postgres";
