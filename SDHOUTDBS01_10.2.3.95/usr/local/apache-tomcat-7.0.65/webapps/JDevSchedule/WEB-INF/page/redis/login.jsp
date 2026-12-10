<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<html>
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<meta name="viewport" content="initial-scale=1, maximum-scale=1">
<title>登陆</title>

<style>
.content {
	font-size: 14px;
	margin: 0;
	padding: 10px;
	text-align: center;
}

.item {
	margin: 10px;
}

.item input {
	width: 200px;
}
</style>

</head>
<body>
	<div class="content">
		<h2>Redis token login</h2>
		<div class="item">
			<label for="userName">用户名：</label><input type="text" name="userName"
				id="userName" placeholder="请输入用户名" value="admin" autocomplete="off" />
		</div>
		<div class="item">
			<label for="password">密码：</label><input type="password"
				name="password" id="password" placeholder="请输入密码" value="__REDACTED__"
				autocomplete="off" />
		</div>
		<div class="item">
			<button type="submit" id="login">登陆</button>
		</div>
	</div>
	<script type="text/javascript" src="../statics/libs/jquery.min.js"></script>
	<script>
			$('#login').on('click',function (e) {
				var userName=$.trim($('#userName').val());
				var password=$.trim($('#password').val());
				$.ajax({
					type:"POST",
					url:"rstlogin",
					data:{
						userName:userName,
						password:password
					},
					dataType:'json',
					success:function (resp) {
						alert(JSON.stringify(resp));
						if(resp.code == "100"){
							//将token存在本地存储，然后跳转到主页面
							localStorage.setItem('redis-token',resp.content.token);
							location.href="main";
						}
					}
				});		
				
			})
			
		</script>

</body>
</html>