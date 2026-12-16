function round(cal_numberic,cal_length){
    if(cal_numberic<0){flg=-1;}else{flg=1;};
    cal_numberic_temp=cal_numberic*flg+0.1^(15-cal_length);
    return int(cal_numberic_temp*10^cal_length+0.5)/10^cal_length*flg;
};
function floor(cal_numberic,cal_length){
    if(cal_numberic<0){flg=-1;}else{flg=1;};
    cal_numberic_temp=cal_numberic*flg+0.1^15;
    return int(cal_numberic_temp*10^cal_length)/10^cal_length*flg;
};
function ceiling(cal_numberic,cal_length){
    if(cal_numberic<0){flg=-1;}else{flg=1;};
    cal_numberic_temp=cal_numberic*flg;
    return (cal_numberic_temp*10^cal_length-(int(cal_numberic_temp*10^cal_length)+0.1^(16-cal_length)))>0?(int(cal_numberic_temp*10^cal_length)/10^cal_length+0.1^cal_length)*flg:int((cal_numberic_temp+0.1^15)*10^cal_length)/10^cal_length*flg;
};
function max(a,b){
    if(a=="_"){return b;}
    else if(b=="_"){return a;}
    else{
	if(a>b){return a;}
        else{return b;}
    }
};
function min(a,b){
     if(a=="_"){return b;}
     else if(b=="_") {return a;}
     else {
	if(a<b){return a;}
        else{return b;}
     }
};
