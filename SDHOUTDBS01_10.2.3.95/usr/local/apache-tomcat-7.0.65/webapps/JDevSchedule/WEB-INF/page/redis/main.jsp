<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<html>
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<meta name="viewport" content="initial-scale=1, maximum-scale=1">
<title>Insert title here</title>
</head>
<body>
	我是Redis存储token主页面
	<button type="button" id="getdata">点我ajax请求主页面数据</button>
	<br />
	<button type="button" id="loginout">点我退出到登陆页面</button>
	<br />
	<script type="text/javascript" src="../statics/libs/jquery.min.js"></script>
	<script>
			$("#getdata").on('click',function(e){
				$.ajax({
					type:"get",
					dataType:"json",
					url:"rstmain",
					headers:{
						token:localStorage.getItem("redis-token")//将token放到请求头中
					},
					success:function(resp){
						alert(JSON.stringify(resp));
						if(resp.code=="100"){
							$('body').append(JSON.stringify(resp));
						}
					}
				});
			});
			
			$("#loginout").on("click",function(){
				localStorage.removeItem("redis-token");
				location.href="login";
			});
		</script>
</body>
</html>