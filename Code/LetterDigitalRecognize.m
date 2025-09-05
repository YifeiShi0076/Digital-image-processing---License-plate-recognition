function final_res=LetterDigitalRecognize(template,letterDigital);
[y,x,z]=size(letterDigital);
   
for k=1:34
sum=0;
for i=1:y
    for j=1:x
         if  template(i,j,k)==letterDigital(i,j) %统计重叠数量
             sum=sum+1;
        end
    end
end
percentage(1,k)=double(sum/(x*y));
end
res= find(percentage>=max(percentage));
res=res(1,1);
% 数字直接返回
if (res>=1)&&(res<=10)
       letter_digital=res-1;
       letter_digital=num2str(letter_digital);
elseif (res>=11)&&(res<=34)
   
% 字母对应序号转字母
% 11-15 ABCDE 16-20FGHIJ 21-25 KLMNP 26-30 QRSTU 31-35 VWXYZ
    if     res==11
         letter_digital='A';
    elseif res==12
         letter_digital='B';
    elseif res==13
         letter_digital='C';
    elseif res==14
         letter_digital='D';
    elseif res==15
         letter_digital='E';
    elseif res==16
         letter_digital='F';
    elseif res==17
         letter_digital='G';
    elseif res==18
         letter_digital='H';
    elseif res==19
         letter_digital='J';
    elseif res==20
         letter_digital='K';
    elseif res==21
         letter_digital='L';
    elseif res==22
         letter_digital='M';
    elseif res==23
         letter_digital='N';
    elseif res==24
         letter_digital='P';
    elseif res==25
         letter_digital='Q';
    elseif res==26
         letter_digital='R';
    elseif res==27
         letter_digital='S';
    elseif res==28
         letter_digital='T';
    elseif res==29
         letter_digital='U';
    elseif res==30
         letter_digital='V';
    elseif res==31
         letter_digital='W';
    elseif res==32
         letter_digital='X';
    elseif res==33
         letter_digital='Y';
    elseif res==34
         letter_digital='Z';    
    end

end
final_res=letter_digital;
