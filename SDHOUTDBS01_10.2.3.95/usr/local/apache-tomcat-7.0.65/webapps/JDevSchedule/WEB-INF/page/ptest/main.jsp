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
	我是主页面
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
					url:"../api/main",
					headers:{
						token:localStorage.getItem("token")//将token放到请求头中
					},
					success:function(resp){
						alert(resp.msg);
						if(resp.success){
							$('body').append(JSON.stringify(resp.data));
						}
					}
				});
			});
			
			$("#loginout").on("click",function(){
				localStorage.removeItem("token");
				location.href="ptest/login";
			});
		</script>
</body>
</html>