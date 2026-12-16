$(function () {
    $('#jqGrid').jqGrid({
        url: '../sys/schedule/list',
        datatype: 'json',
        colModel: [
			{ label: 'ID', name: 'id',index: 'id',key: true ,hidedlg: true, hidden:true},
			{ label: 'ベンダーCD', name: 'vender', width: 80 ,sortable: false},
			{ label: 'ベンダー名', name: 'SupplierName', width: 200 ,sortable: false},
			{ label: '店舗CD', name: 'branchcode', width: 60 ,sortable: false},
			{ label: '店舗名', name: 'BranchName', width: 100 ,sortable: false},
			{ label: '曜日CD', name: 'weekday', width: 60 ,sortable: false},
			{ label: '曜日名', name: 'weekdayname', width: 60 ,sortable: false},
			{ label: '配達日', name: 'deliveryDays', width: 80,sortable: false},
			{ label: '登録者', name: 'CreateName', width: 100,sortable: false},
			{ label: '登録日', name: 'CreateTime', width: 80,sortable: false},
			{ label: '修正者', name: 'ModifyName', width: 100,sortable: false},
			{ label: '修正日', name: 'ModifyTime', width: 80,sortable: false}
        ],
		viewrecords: true,
        height: 385,
        rowNum: 10,
		rowList : [10,30,50],
        rownumbers: true, 
        rownumWidth: 50, 
        autowidth:true,
        multiselect: true,
        pager: '#jqGridPager',
        jsonReader : {
            root: 'page.list',
            page: 'page.currPage',
            total: 'page.totalPage',
            records: 'page.totalCount'
        },
        prmNames : {
            page:'page', 
            rows:'limit', 
            order: 'order'
        },
        gridComplete:function(){
        	//隐藏grid底部滚动条
        	$('#jqGrid').closest('.ui-jqgrid-bdiv').css({ 'overflow-x' : 'hidden' }); 
        }
    });
    $('.ui-pg-selbox').css('width','38px');
});


var vm = new Vue({
	el:'#rrapp',
	data:{
		q:{
			vendorCode: null,
			storeCode: null
		},
		showList: true,
		title:null,
		schedule:{
			id:0,
			weekdayname:''
		},
		optionFlag:false,
		options: [
		   {text:'日曜日',value:'1'},
		   {text:'月曜日',value:'2'},
		   {text:'火曜日',value:'3'},
		   {text:'水曜日',value:'4'},
		   {text:'木曜日',value:'5'},
		   {text:'金曜日',value:'6'},
		   {text:'土曜日',value:'7'}
        ]
	},
	methods: {
		query: function () {
			vm.reload();
		},
		add: function(){
			vm.showList = false;
			vm.title = '新規';
			vm.schedule = {
					id:0,
					weekdayname:''
				};
			vm.optionFlag = false;
		},
		update: function () {
			var id = getSelectedRow();
			if(id == null){
				return ;
			}
			var loading = layer.load(2);
			vm.showList = false;
            vm.title = '編集';
            vm.optionFlag = true;
            vm.schedule = {};
//            $('.sel_name').prop('disabled',true);
			vm.getSchedule(id*1,loading);
		},
		del: function () {
			var IDs = getSelectedRows();
			if(IDs == null){
				return ;
			}
			confirm('削除を行います。よろしいですか。', function(){
				var loading = layer.load(2);
				$.ajax({
					type: 'POST',
				    url: '../sys/schedule/delete',
				    data: JSON.stringify(IDs),
				    success: function(r){
				    	layer.close(loading);
						if(r.code === 0){
							alert('削除が完了しました。','1','削除', function(){
                                vm.reload();
							});
						}else{
							alert(r.msg,'2','削除');	
						}
					},
					error:function(){
						layer.close(loading);
						alert('削除が失敗しました。','2','削除');	
					}
				});
			});
		},
		down: function () {
		    var jsono = [{
	            'vendorCD': '',
	            'storeCD': '',
	            'weekday': '',
	            'weekdayname': '',
	            'deliveryDays': ''
		    }];
		    downloadExl(jsono);
		},
		upload: function () {
			$('input[type=file]').click();
		},
		onxlfClick: function (e) {
		    if(!e.target.files) {
		        return;
		    }
		    var loading = layer.load(2);
		    var f = e.target.files[0];
		    var $x = this;
		    $('#xlf').val('');
		    var reader = new FileReader();
		    reader.onload = function (we) {
		    	try {
		    		var data = we.target.result;
		    		$x.wb = XLSX.read(data, {
		    			type: 'binary'
		    		});
		    		var info = XLSX.utils.sheet_to_json($x.wb.Sheets[$x.wb.SheetNames[0]]);
		    		vm.uploadData(info,loading);
		    	}catch (et) {
		    		layer.close(loading);
		    		alert('取込が失敗しました。','2','取込');
		    		return;
		    	}
		    };
		    reader.readAsBinaryString(f);
		},		
		uploadData: function (info,loading) {
			var name=localStorage.getItem('userName');
			for(var i=0; i<info.length;i++) {
				info[i].userName = name;
				info[i].vendorCD = info[i].vendorCD+'';
			}
			$.ajax({
				type: 'POST',
			    url: '../sys/schedule/uploadData',
			    data: JSON.stringify(info),		    
			    success: function(r){
			    	layer.close(loading);
			    	if(r.code === 0){
						alert('取込が完了しました。','1','取込', function(){
							vm.reload();
						});
					}else{
						if(r.msg.indexOf('UNIQUE KEY 違反') !== -1) {
							r.msg = '同じ ベーダーCDと店CDと曜日が存在します。オブジェクトには重複したキーを挿入できません。';
						}
						alert(r.msg,'2','取込');	
					}
				},
				error:function(){
					layer.close(loading);
					alert('取込が失敗しました。','2','取込');
				}
			});
		},		
		saveOrUpdate: function () {
			var loading = layer.load(2);
			vm.schedule.weekdayname = $('.sel_name option:selected').text().trim().substring(0,2);
			vm.schedule.createName = localStorage.getItem('userName');
			vm.schedule.modifyName = localStorage.getItem('userName');
			var url = vm.schedule.id === 0 ? '../sys/schedule/save' : '../sys/schedule/update';
			$.ajax({
				type: 'POST',
			    url: url,
			    data: JSON.stringify(vm.schedule),
			    success: function(r){
			    	layer.close(loading);
			    	if(r.code === 0){
						alert('登録が完了しました。','1','登録', function(){
							vm.reload();
						});
					}else{
						if(r.msg.indexOf('UNIQUE KEY 違反') !== -1) {
							r.msg = '同じ ベーダーCDと店CDと曜日が存在します。オブジェクトには重複したキーを挿入できません。';
						}
						alert(r.msg,'2','登録');						
					}
				},
				error:function(){
					layer.close(loading);
					alert('登録が失敗しました。','2','登録');
				}
			});
		},
		getSchedule: function(ID,loading){
			$.ajax({
				type: 'POST',
			    url: '../sys/schedule/info',
			    data: JSON.stringify(ID),
			    success: function(r){
			    	layer.close(loading);
			    	if(r.code === 0){
			    		vm.schedule = r.schedule;
					}else{
						alert('検索スケジュールが失敗しました','2','検索');	
					}
				},
				error : function() {
					layer.close(loading);
					alert('検索スケジュールが失敗しました','2','検索');
				}
			});			
		},
		reload: function () {
			vm.showList = true;
			var page = $('#jqGrid').jqGrid('getGridParam','page');
			$('#jqGrid').jqGrid('setGridParam',{ 
                postData:{'vender': vm.q.vendorCode,'store': vm.q.storeCode},
                page:page
            }).trigger('reloadGrid');
		}
	}
});

