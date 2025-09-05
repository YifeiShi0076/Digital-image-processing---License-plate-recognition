function res=DigitalRecognize(digital,template)
[y,x,z]=size(template);
   
for k=1:10
sum=0;
for i=1:y
    for j=1:x
         if  digital(i,j,k)==template(i,j) %统计重叠
             sum=sum+1;
        end
    end
end
percentage(1,k)=sum/(x*y);
end
chepai= find(percentage>=max(percentage));
res=chepai-1;
res=num2str(res);