function res=HanziRecognize(template,hanzi);
    [y,x,z]=size(hanzi);
    for k=1:21
        sum=0;
        for i=1:y
            for j=1:x
                 if  template(i,j,k)==hanzi(i,j) % 统计像素重叠数量
                     sum=sum+1;
                end
            end
        end
        percentage(1,k)=double(sum/(x*y));
    end
    res= find(percentage>=max(percentage));
    disp(num2str(res));
    if  res == 1
        res = '川';
    elseif res == 2
        res = '赣';
    elseif res == 3
        res = '贵';
    elseif res == 4
        res = '黑';
    elseif res == 5
        res = '吉';
    elseif res == 6
        res = '冀';
    elseif res == 7
        res = '津';
    elseif res == 8
        res = '晋';
    elseif res == 9
        res = '京';
    elseif res == 10
        res = '辽';
    elseif res == 11
        res = '鲁';
    elseif res == 12
        res = '蒙';
    elseif res == 13
        res = '闽';
    elseif res == 14
        res = '宁';
    elseif res == 15
        res = '陕';
    elseif res == 16
        res = '苏';
    elseif res == 17
        res = '皖';
    elseif res == 18
        res = '湘';
    elseif res == 19
        res = '豫';
    elseif res == 20
        res = '粤';
    elseif res == 21
        res = '浙';
    end