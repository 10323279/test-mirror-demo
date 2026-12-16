/*
mssql Data Transfer

shiro 权限需要添加的表结构
t_resource        资源表
t_role            角色表
t_user            用户表
t_role_resource   角色资源关联表
t_user_role       用户角色关联表

Date: 2017-06-12 15:36:25
*/

-- create database dbordersysusermanage;

-- ----------------------------
-- Table structure for `sys_log`
-- ----------------------------
 if ( object_id('sys_log') is not null ) drop table  sys_log
CREATE TABLE sys_log (
  id int  identity(1,1) NOT NULL  ,
  username varchar(50) DEFAULT NULL  ,
  operation varchar(50) DEFAULT NULL  ,
  method varchar(200) DEFAULT NULL  ,
  params varchar(5000) DEFAULT NULL  ,
  ip varchar(64) DEFAULT NULL  ,
  create_date datetime DEFAULT NULL  ,
  PRIMARY KEY (id)
)  ;

-- ----------------------------
-- Records of sys_log
-- ----------------------------
SET IDENTITY_INSERT sys_menu off 
SET IDENTITY_INSERT sys_log ON  
 
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date) VALUES ('9', 'admin', '删除用户', 'com.tre.controller.SysUserController.delete()', '[3,4]', '127.0.0.1', '2017-06-15 12:57:11');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('10', 'admin', '删除角色', 'com.tre.controller.SysRoleController.delete()', '[1,2]', '127.0.0.1', '2017-06-15 12:57:17');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('11', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1478833871000,\"email\":\"root@admin.io\",\"mobile\":\"13555707715\",\"roleIdList\":[],\"status\":1,\"userId\":1,\"username\":\"admin\"}', '127.0.0.1', '2017-06-15 12:57:41');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('12', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1478833871000,\"email\":\"r&d@r&d.io\",\"mobile\":\"13612345678\",\"roleIdList\":[],\"status\":1,\"userId\":1,\"username\":\"admin\"}', '127.0.0.1', '2017-06-15 12:57:59');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('13', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1478833871000,\"email\":\"melove_java@163.omc\",\"mobile\":\"13612345678\",\"roleIdList\":[],\"status\":1,\"userId\":1,\"username\":\"admin\"}', '127.0.0.1', '2017-06-15 12:58:30');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('14', 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{\"email\":\"development@R&D.com\",\"mobile\":\"1234567890123\",\"roleIdList\":[],\"status\":1,\"username\":\"development\"}', '127.0.0.1', '2017-06-15 13:01:45');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('15', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1497502905000,\"createUserId\":1,\"email\":\"development@R&D.com\",\"mobile\":\"123456789012\",\"roleIdList\":[],\"status\":1,\"userId\":2,\"username\":\"development\"}', '127.0.0.1', '2017-06-15 13:02:16');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('16', 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{\"email\":\"testing@R&D.com\",\"mobile\":\"1234567890123\",\"roleIdList\":[],\"status\":1,\"username\":\"testing\"}', '127.0.0.1', '2017-06-15 13:03:05');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('17', 'admin', '保存用户', 'com.tre.controller.SysUserController.save()', '{\"email\":\"document@R&D.com\",\"mobile\":\"1234567890123\",\"roleIdList\":[],\"status\":1,\"username\":\"document\"}', '127.0.0.1', '2017-06-15 13:04:07');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('18', 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{\"menuIdList\":[1,2,15,16,17,3,19,20,21,4,23,24,25,5,29],\"remark\":\"开发人员\",\"roleName\":\"开发人员\"}', '127.0.0.1', '2017-06-15 13:08:50');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('19', 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{\"menuIdList\":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],\"remark\":\"测试人员\",\"roleName\":\"测试人员\"}', '127.0.0.1', '2017-06-15 13:09:10');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('20', 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{\"menuIdList\":[1,2,15,3,19,4,23],\"remark\":\"文档工程师\",\"roleName\":\"文档工程师\"}', '127.0.0.1', '2017-06-15 13:10:33');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('21', 'admin', '保存角色', 'com.tre.controller.SysRoleController.save()', '{\"menuIdList\":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],\"remark\":\"admin\",\"roleName\":\"admin\"}', '127.0.0.1', '2017-06-15 13:11:36');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('22', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1497237071000,\"email\":\"admin@R&D.com\",\"mobile\":\"1234567890123\",\"roleIdList\":[1],\"status\":1,\"userId\":1,\"username\":\"admin\"}', '127.0.0.1', '2017-06-15 13:12:34');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('23', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1497503047000,\"createUserId\":1,\"email\":\"document@R&D.com\",\"mobile\":\"1234567890123\",\"roleIdList\":[4],\"status\":1,\"userId\":4,\"username\":\"document\"}', '127.0.0.1', '2017-06-15 13:12:55');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('24', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1497502985000,\"createUserId\":1,\"email\":\"testing@R&D.com\",\"mobile\":\"1234567890123\",\"roleIdList\":[3],\"status\":1,\"userId\":3,\"username\":\"testing\"}', '127.0.0.1', '2017-06-15 13:13:12');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('25', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1497502905000,\"createUserId\":1,\"email\":\"development@R&D.com\",\"mobile\":\"1234567890123\",\"roleIdList\":[2],\"status\":1,\"userId\":2,\"username\":\"development\"}', '127.0.0.1', '2017-06-15 13:13:27');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('26', 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{\"createTime\":1497503496000,\"createUserId\":1,\"menuIdList\":[1,2,15,16,17,18,3,19,20,21,22,4,23,24,25,26,5,29],\"remark\":\"admin\",\"roleId\":1,\"roleName\":\"admin\"}', '127.0.0.1', '2017-06-15 13:14:08');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('27', 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{\"createTime\":1497503330000,\"createUserId\":1,\"menuIdList\":[1,2,15,16,3,19,20,4,23,24,5],\"remark\":\"开发人员\",\"roleId\":2,\"roleName\":\"开发人员\"}', '127.0.0.1', '2017-06-15 13:14:34');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('28', 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{\"createTime\":1497503350000,\"createUserId\":1,\"menuIdList\":[1,2,15,16,17,3,19,20,21,4,23,24,25,5,29],\"remark\":\"测试人员\",\"roleId\":3,\"roleName\":\"测试人员\"}', '127.0.0.1', '2017-06-15 13:14:45');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('29', 'admin', '修改角色', 'com.tre.controller.SysRoleController.update()', '{\"createTime\":1497503433000,\"createUserId\":1,\"menuIdList\":[1,2,15,3,19,4,23],\"remark\":\"文档工程师\",\"roleId\":4,\"roleName\":\"文档工程师\"}', '127.0.0.1', '2017-06-15 13:15:07');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('30', 'admin', '修改密码', 'com.tre.controller.SysUserController.password()', '\"admin\"', '127.0.0.1', '2017-06-15 13:15:29');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('31', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1497503047000,\"createUserId\":1,\"email\":\"document@R&D.com\",\"mobile\":\"1234567890123\",\"roleIdList\":[4],\"status\":0,\"userId\":4,\"username\":\"document\"}', '127.0.0.1', '2017-06-15 13:33:13');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('32', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1497503047000,\"createUserId\":1,\"email\":\"document@R&D.com\",\"mobile\":\"1234567890123\",\"roleIdList\":[4],\"status\":0,\"userId\":4,\"username\":\"document\"}', '127.0.0.1', '2017-06-15 13:33:19');
INSERT INTO sys_log (id,username,operation,method,params,ip,create_date)  VALUES ('33', 'admin', '修改用户', 'com.tre.controller.SysUserController.update()', '{\"createTime\":1497503047000,\"createUserId\":1,\"email\":\"document@R&D.com\",\"mobile\":\"1234567890123\",\"roleIdList\":[4],\"status\":1,\"userId\":4,\"username\":\"document\"}', '127.0.0.1', '2017-06-15 13:33:21');

-- ----------------------------
-- Table structure for sys_menu
-- ----------------------------
 if ( object_id('sys_menu') is not null ) drop table  sys_menu
CREATE TABLE sys_menu (
  menu_id int identity(1,1) NOT NULL  ,
  parent_id int DEFAULT NULL  ,
  name varchar(50) DEFAULT NULL  ,
  url varchar(200) DEFAULT NULL  ,
  perms varchar(500) DEFAULT NULL   ,
  type int  DEFAULT NULL  ,
  icon varchar(50) DEFAULT NULL  ,
  order_num int  DEFAULT NULL  ,
  PRIMARY KEY (menu_id)
)  
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'メニューテーブル'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_menu'
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'父菜单ID，一级菜单为0'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_menu'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'parent_id'
 
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'菜单URL'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_menu'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'url'								
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'授权(多个用逗号分隔，如：user:list,user:create)'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_menu'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'perms'		
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'类型   0：目录   1：菜单   2：按钮'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_menu'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'type'	
								
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'菜单图标'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_menu'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'icon'								
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'排序'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_menu'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'order_num'								
-- ----------------------------
-- Records of sys_menu
-- ----------------------------
SET IDENTITY_INSERT sys_log off
SET IDENTITY_INSERT sys_menu ON  
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('1', '0', '系统管理', null, null, '0', 'fa fa-cog', '0');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('2', '1', '管理员列表', 'sys/user.html', null, '1', 'fa fa-user', '1');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('3', '1', '角色管理', 'sys/role.html', null, '1', 'fa fa-user-secret', '2');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('4', '1', '菜单管理', 'sys/menu.html', null, '1', 'fa fa-th-list', '3');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('5', '1', 'SQL监控', 'druid/sql.html', null, '1', 'fa fa-bug', '4');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('15', '2', '查看', null, 'sys:user:list,sys:user:info', '2', null, '6');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('16', '2', '新增', null, 'sys:user:save,sys:role:select', '2', null, '7');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('17', '2', '修改', null, 'sys:user:update,sys:role:select', '2', null, '8');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('18', '2', '删除', null, 'sys:user:delete', '2', null, '9');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('19', '3', '查看', null, 'sys:role:list,sys:role:info', '2', null, '10');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('20', '3', '新增', null, 'sys:role:save,sys:menu:perms', '2', null, '11');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('21', '3', '修改', null, 'sys:role:update,sys:menu:perms', '2', null, '12');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('22', '3', '删除', null, 'sys:role:delete', '2', null, '13');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('23', '4', '查看', null, 'sys:menu:list,sys:menu:info', '2', null, '14');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('24', '4', '新增', null, 'sys:menu:save,sys:menu:select', '2', null, '15');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('25', '4', '修改', null, 'sys:menu:update,sys:menu:select', '2', null, '16');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('26', '4', '删除', null, 'sys:menu:delete', '2', null, '17');
INSERT INTO sys_menu (menu_id,parent_id,name,url,perms,type,icon,order_num) VALUES ('29', '1', '系统日志', 'sys/log.html', 'sys:log:list', '1', 'fa fa-file-text-o', '5');

-- ----------------------------
-- Table structure for sys_role
-- ----------------------------

if object_id('sys_role') is not null drop table sys_role;
CREATE TABLE sys_role (
  role_id int identity(1,1) NOT NULL  ,
  role_name varchar(100) DEFAULT NULL  ,
  remark varchar(100) DEFAULT NULL  ,
  create_user_id int DEFAULT NULL  ,
  create_time datetime DEFAULT NULL  ,
  PRIMARY KEY (role_id)
)   
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'角色'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_role'
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'角色名称'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_role'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'role_name'
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'备注'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_role'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'remark'
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'创建者ID'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_role'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'create_user_id'
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'创建时间'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_role'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'create_time'

-- ----------------------------
-- Records of sys_role
-- ----------------------------
SET IDENTITY_INSERT sys_menu off  ; 
SET IDENTITY_INSERT sys_role ON  ; 
INSERT INTO sys_role (role_id,role_name,remark,create_user_id,create_time) VALUES ('1', 'admin', 'admin', '1', '2017-06-15 13:11:36');
INSERT INTO sys_role (role_id,role_name,remark,create_user_id,create_time) VALUES ('2', '开发人员', '开发人员', '1', '2017-06-15 13:08:50');
INSERT INTO sys_role (role_id,role_name,remark,create_user_id,create_time)VALUES ('3', '测试人员', '测试人员', '1', '2017-06-15 13:09:10');
INSERT INTO sys_role (role_id,role_name,remark,create_user_id,create_time) VALUES ('4', '文档工程师', '文档工程师', '1', '2017-06-15 13:10:33');



-- ----------------------------
-- Table structure for sys_role_menu
-- ----------------------------
if object_id('sys_role_menu') is not null drop table sys_role_menu
CREATE TABLE sys_role_menu (
  id int identity(1,1) NOT NULL  ,
  role_id int DEFAULT NULL ,
  menu_id int DEFAULT NULL ,
  PRIMARY KEY (id)
)  
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'角色与菜单对应关系'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_role_menu'
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'菜单ID'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_role_menu' 
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'role_id'
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'角色ID'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_role_menu'
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'menu_id'


-- ----------------------------
-- Records of sys_role_menu
-- ----------------------------
SET IDENTITY_INSERT sys_role off  ; 
SET IDENTITY_INSERT sys_role_menu ON  ; 
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('103', '5', '1');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('104', '5', '2');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('105', '5', '15');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('106', '5', '16');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('107', '5', '17');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('108', '5', '18');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('109', '5', '3');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('110', '5', '19');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('111', '5', '20');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('112', '5', '21');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('113', '5', '22');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('114', '5', '4');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('115', '5', '23');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('116', '5', '24');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('117', '5', '25');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('118', '5', '26');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('119', '5', '5');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('120', '5', '29');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('121', '6', '1');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('122', '6', '2');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('123', '6', '15');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('124', '6', '3');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('125', '6', '19');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('126', '6', '4');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('127', '6', '23');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('128', '7', '1');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('129', '7', '2');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('130', '7', '15');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('131', '7', '16');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('132', '7', '17');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('133', '7', '18');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('134', '7', '3');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('135', '7', '19');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('136', '7', '20');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('137', '7', '21');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('138', '7', '22');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('139', '7', '4');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('140', '7', '23');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('141', '7', '24');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('142', '7', '25');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('143', '7', '26');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('144', '7', '5');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('145', '7', '29');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('146', '1', '1');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('147', '1', '2');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('148', '1', '15');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('149', '1', '16');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('150', '1', '17');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('151', '1', '18');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('152', '1', '3');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('153', '1', '19');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('154', '1', '20');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('155', '1', '21');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('156', '1', '22');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('157', '1', '4');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('158', '1', '23');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('159', '1', '24');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('160', '1', '25');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('161', '1', '26');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('162', '1', '5');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('163', '1', '29');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('164', '2', '1');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('165', '2', '2');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('166', '2', '15');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('167', '2', '16');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('168', '2', '3');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('169', '2', '19');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('170', '2', '20');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('171', '2', '4');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('172', '2', '23');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('173', '2', '24');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('174', '2', '5');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('175', '3', '1');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('176', '3', '2');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('177', '3', '15');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('178', '3', '16');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('179', '3', '17');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('180', '3', '3');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('181', '3', '19');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('182', '3', '20');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('183', '3', '21');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('184', '3', '4');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('185', '3', '23');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('186', '3', '24');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('187', '3', '25');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('188', '3', '5');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('189', '3', '29');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('190', '4', '1');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('191', '4', '2');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('192', '4', '15');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('193', '4', '3');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('194', '4', '19');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('195', '4', '4');
INSERT INTO sys_role_menu(id,role_id,menu_id) VALUES ('196', '4', '23');


-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
if object_id('sys_user') is not null drop table sys_user;
CREATE TABLE sys_user (
  user_id int NOT NULL ,
  username varchar(50) NOT NULL  ,
  password varchar(100) DEFAULT NULL  ,
  email varchar(100) DEFAULT NULL  ,
  mobile varchar(100) DEFAULT NULL  ,
  status tinyint  DEFAULT NULL ,
  create_user_id int DEFAULT NULL  ,
  create_time datetime DEFAULT NULL ,
  PRIMARY KEY (user_id),
) 

EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'系统用户'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_user'
EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'状态  0：禁用   1：正常'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_user' 
                                ,@level2type=N'COLUMN'
                                ,@level2name=N'status'

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO sys_user VALUES ('1', 'admin', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'admin@R&D.com', '1234567890123', '1', null, '2017-06-12 11:11:11');
INSERT INTO sys_user VALUES ('2', 'development', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'development@R&D.com', '1234567890123', '1', '1', '2017-06-15 13:01:45');
INSERT INTO sys_user VALUES ('3', 'testing', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'testing@R&D.com', '1234567890123', '1', '1', '2017-06-15 13:03:05');
INSERT INTO sys_user VALUES ('4', 'document', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'document@R&D.com', '1234567890123', '1', '1', '2017-06-15 13:04:07');

-- ----------------------------
-- Table structure for sys_user_role
-- ----------------------------
if object_id('sys_user_role') is not null drop table sys_user_role;
CREATE TABLE sys_user_role (
  id int identity(1,1) not null ,
  user_id int DEFAULT NULL ,
  role_id int DEFAULT NULL  ,
  PRIMARY KEY (id)
) 

EXEC sys.sp_addextendedproperty  @name=N'MS_Description'
                                ,@value=N'用户与角色对应关系'
                                ,@level0type=N'SCHEMA'
                                ,@level0name=N'dbo'
                                ,@level1type=N'TABLE'
                                ,@level1name=N'sys_user_role'

-- ----------------------------
-- Records of sys_user_role
-- ----------------------------
SET IDENTITY_INSERT sys_role_menu off  ; 
SET IDENTITY_INSERT sys_user_role ON  ; 
INSERT INTO sys_user_role (id, user_id, role_id) VALUES ('7', '1', '1');
INSERT INTO sys_user_role (id, user_id, role_id) VALUES ('9', '3', '3');
INSERT INTO sys_user_role (id, user_id, role_id) VALUES ('10', '2', '2');
INSERT INTO sys_user_role (id, user_id, role_id) VALUES ('13', '4', '4');
SET IDENTITY_INSERT sys_user_role off
