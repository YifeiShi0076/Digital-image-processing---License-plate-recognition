function res=LetterRecognize(template,letter);
    [y,x,z]=size(letter);
    for k=1:24
        sum=0;
        for i=1:y
            for j=1:x
                 if  template(i,j,k)==letter(i,j) % 统计像素重叠
                     sum=sum+1;
                end
            end
        end
        percentage(1,k)=sum/(x*y);
    end
    res= find(percentage>=max(percentage));
    if res==1
        res='A';
    elseif res==2
        res='B';
    elseif res==3
        res='C';
    elseif res==4
        res='D';
    elseif res==5
        res='E';
    elseif res==6
        res='F';
    elseif res==7
        res='G';
    elseif res==8
        res='H';
    elseif res==9
        res='J';
    elseif res==10
        res='K';
    elseif res==11
        res='L';
    elseif res==12
        res='M';
    elseif res==13
        res='N';
    elseif res==14
        res='P';
    elseif res==15
        res='Q';
    elseif res==16
        res='R';
    elseif res==17
        res='S';
    elseif res==18
        res='T';
    elseif res==19
        res='U';
    elseif res==20
        res='V';
    elseif res==21
        res='W';
    elseif res==22
        res='X';
    elseif res==23
        res='Y';
    elseif res==24
        res='Z';
    end