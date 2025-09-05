classdef LicensePlateRecognitionApp < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure             matlab.ui.Figure
        OriginalImagePanel   matlab.ui.container.Panel
        OriginalImageAxes    matlab.ui.control.UIAxes
        AdjustmentPanel      matlab.ui.container.Panel

        WRLabel              matlab.ui.control.Label
        WGLabel              matlab.ui.control.Label
        WBLabel              matlab.ui.control.Label
        WREdit               matlab.ui.control.NumericEditField
        WGEdit               matlab.ui.control.NumericEditField
        WBEdit               matlab.ui.control.NumericEditField

        EdgeTypePanel        matlab.ui.container.Panel
        EdgeTypeLabel        matlab.ui.control.Label
        EdgeTypeDropDown     matlab.ui.control.DropDown

        PixelRemovalPanel    matlab.ui.container.Panel
        NoiseThresholdLabel  matlab.ui.control.Label
        NoiseThresholdEdit   matlab.ui.control.NumericEditField

        HistogramPanel       matlab.ui.container.Panel
        HistogramEdit        matlab.ui.control.NumericEditField
        HistogramLabel       matlab.ui.control.Label

        MorphologyPanel         matlab.ui.container.Panel
        MorphologyLabel         matlab.ui.control.Label
        MorphologyEdit_M       matlab.ui.control.NumericEditField
        MorphologyEdit_N         matlab.ui.control.NumericEditField

        MinSizePanel         matlab.ui.container.Panel
        MinSizeLabel         matlab.ui.control.Label
        MinSizeEditHeight        matlab.ui.control.NumericEditField
        MinSizeEditWidth         matlab.ui.control.NumericEditField

        BorderRemovePanel         matlab.ui.container.Panel
        BorderRemoveLabel         matlab.ui.control.Label
        BorderWidthThreshold       matlab.ui.control.NumericEditField

        MedianFilterPanel    matlab.ui.container.Panel
        FilterSizeLabel      matlab.ui.control.Label
        FilterSizeEdit_M     matlab.ui.control.NumericEditField
        FilterSizeEdit_N     matlab.ui.control.NumericEditField

        StartProcessButton   matlab.ui.control.Button 
        ResultsPanel         matlab.ui.container.Panel
        ResultAxesArray      matlab.ui.control.UIAxes
        BrowseButton         matlab.ui.control.Button
        ImagePathField       matlab.ui.control.EditField
        LoadedImage
    end

    methods (Access = private)

        function onEditValueChanged(app, src, event, extraParam)
            disp('Edit value changed');
        end

        function onBrowseButtonPushed(app)
            [file, path] = uigetfile({'*.png;*.jpg;*.jpeg;*.bmp', '图像文件 (*.png, *.jpg, *.bmp)'});
            if isequal(file, 0)
                return;
            end
            fullPath = fullfile(path, file);
            app.ImagePathField.Value = fullPath;

            try
                img = imread(fullPath);
                app.LoadedImage = img;
                imshow(img, 'Parent', app.OriginalImageAxes);
                title(app.OriginalImageAxes, '原始图像');
            catch ME
                uialert(app.UIFigure, ['无法读取图像: ' ME.message], '读取错误');
            end
        end

        %% 开始处理按钮回调
        function onStartProcessButtonPushed(app)
            if isempty(app.LoadedImage)
                uialert(app.UIFigure, '请先加载图像！', '提示');
                return;
            end

            try
                disp('开始处理...');
            
                disp(['Noise Threshold = ', num2str(app.NoiseThresholdEdit.Value)]);
                disp(['Filter Size = ', num2str(app.FilterSizeEdit_M.Value)]);
    
                %% 获取图像
                img_path = app.ImagePathField.Value;
                I = imread(img_path);
                disp(['img path:',img_path]);
    
                %% 带权重的灰度化
                
                if size(I,3) == 3 % 如果是彩色图
                    disp('彩色图像输入');
                    wr = app.WREdit.Value;
                    wg = app.WGEdit.Value;
                    wb = app.WBEdit.Value;

                    R = I(:,:,1);
                    G = I(:,:,2);
                    B = I(:,:,3);
                    % 带权重的灰度化
                    grayI = wr*R+wg*G+wb*B;
                    cla(app.ResultAxesArray(1));
                    imshow(grayI, 'Parent', app.ResultAxesArray(1));
                    title(app.ResultAxesArray(1), ['灰度化结果(wr=',num2str(wr),',wg=',num2str(wg),',wb=',num2str(wb),')']);
                   
                else
                    disp('非彩色图像输入');
                    grayI = I;
                    cla(app.ResultAxesArray(1));
                    imshow(grayI, 'Parent', app.ResultAxesArray(1));
                    title(app.ResultAxesArray(1), '非彩色图像跳过灰度化步骤');
                end
    
                %% 中值滤波去噪
                % 中值滤波模板大小
                filterSize_m = app.FilterSizeEdit_M.Value;
                filterSize_n = app.FilterSizeEdit_N.Value;
                disp(['中值滤波模板尺寸m:',num2str(filterSize_m)]);
                disp(['中值滤波模板尺寸n:',num2str(filterSize_n)])
                medI = medfilt2(grayI,[filterSize_m filterSize_n],'symmetric');
    
                cla(app.ResultAxesArray(2));
                imshow(medI, 'Parent', app.ResultAxesArray(2));
                title(app.ResultAxesArray(2), '中值滤波去噪');
    
                %% 边缘检测
                % 获取边缘检测算子类型
                edgeType = app.EdgeTypeDropDown.Value;
                disp(['edgeType:',edgeType])
    
                edgeI = edge(medI, edgeType);
    
                cla(app.ResultAxesArray(3));
                imshow(edgeI, 'Parent', app.ResultAxesArray(3));
                title(app.ResultAxesArray(3), [edgeType,'算子边缘检测结果']);
    
                %% 形态学腐蚀和膨胀
                se1=[1;1;1]; % 线型结构元素 
                etchI=imerode(edgeI,se1);    % 腐蚀图像
                
                se2_m=app.MorphologyEdit_M.Value;
                se2_n=app.MorphologyEdit_N.Value;

                se2=strel('rectangle',[se2_m,se2_n]); % 矩形结构元素
                FillI=imclose(etchI,se2);% 膨胀图像
    
                cla(app.ResultAxesArray(4));
                imshow(FillI, 'Parent', app.ResultAxesArray(4));
                title(app.ResultAxesArray(4), '形态学处理结果');
    
                %% 均值滤波平滑处理
                mean_filter = fspecial('average', [3 3]);
                smoothedI = imfilter(FillI, mean_filter, 'replicate');
    
                cla(app.ResultAxesArray(5));
                imshow(smoothedI, 'Parent', app.ResultAxesArray(5));
                title(app.ResultAxesArray(5), '均值滤波平滑处理结果');

                %% 像素块移除
                removeThreshold = app.NoiseThresholdEdit.Value;
                PixelRemovedI=bwareaopen(smoothedI,removeThreshold); % 移除面积小于阈值的像素块
    
                cla(app.ResultAxesArray(6));
                imshow(PixelRemovedI, 'Parent', app.ResultAxesArray(6));
                title(app.ResultAxesArray(6), '像素块移除结果');
    
                %% 初步定位-确定行的起始和终止位置
                [y,x] = size(PixelRemovedI);
                pos1 = double(PixelRemovedI);
    
                Y1 = zeros(y,1);
                for i=1:y
                    for j=1:x
                        if pos1(i,j)==1
                            Y1(i,1) = Y1(i,1)+1;
                        end
                    end
                end
    
                [temp,MaxY]=max(Y1); % Y方向车牌区域确定。返回行向量temp和MaxY，temp向量记录Y1的每列的最大值，MaxY向量记录Y1每列最大值的行号
                PY1=MaxY;
                while ((Y1(PY1,1)>=50)&&(PY1>1))
                        PY1=PY1-1;
                end
                PY2=MaxY;
                while ((Y1(PY2,1)>=50)&&(PY2<y))
                        PY2=PY2+1;
                end
                IY=I(PY1:PY2,:,:);
    
                %% 初步定位-确定列的起始和终止位置
                X1=zeros(1,x);
                for j=1:x
                    for i=PY1:PY2
                        if pos1(i,j,1)==1
                                X1(1,j) = X1(1,j)+1;               
                         end  
                    end       
                end
                PX1=1;
                while ((X1(1,PX1)<3)&&(PX1<x))
                       PX1=PX1+1;
                end    
                PX3=x;
                while ((X1(1,PX3)<3)&&(PX3>PX1))
                        PX3=PX3-1;
                end
                PostionI1=I(PY1:PY2,PX1:PX3,:);
  
                cla(app.ResultAxesArray(7));
                imshow(PostionI1, 'Parent', app.ResultAxesArray(7));
                title(app.ResultAxesArray(7), '初步定位结果');

                %% hsv颜色掩膜+车牌颜色自动识别
                hsvI = rgb2hsv(PostionI1);
                HanziPos = hsvI(:,:,1); S = hsvI(:,:,2); V = hsvI(:,:,3);
                
                % 定义颜色掩膜
                blueMask   = (HanziPos >= 0.55 & HanziPos <= 0.75) & S >= 0.3 & V >= 0.2;
                yellowMask = (HanziPos >= 0.10 & HanziPos <= 0.17) & S >= 0.3 & V >= 0.3;
                greenMask  = (HanziPos >= 0.25 & HanziPos <= 0.45) & S >= 0.2 & V >= 0.2;
                whiteMask  = (S <= 0.2 & V >= 0.8); 
                
                % 统计不同颜色掩膜的像素数
                colorCounts = [sum(blueMask(:)), sum(yellowMask(:)), sum(greenMask(:)), sum(whiteMask(:))];
                colorNames = {'蓝底', '黄底', '绿底（新能源）', '白底（警用）'};
                masks = {blueMask, yellowMask, greenMask, whiteMask};
                
                % 自动识别颜色
                [~, colorIndex] = max(colorCounts);
                finalMask = masks{colorIndex};
                detectedColor = colorNames{colorIndex};
                disp(['自动识别车牌颜色：', detectedColor]);

                %% 直方图均衡化
                PositionI1_gray=im2gray(PostionI1); %将RGB图像转化为灰度图像

                cla(app.ResultAxesArray(8));
                imshow(PositionI1_gray, 'Parent', app.ResultAxesArray(8));
                title(app.ResultAxesArray(8), '灰度化处理');

                bins = app.HistogramEdit.Value;
                % 根据个人调试经验，绿底和蓝底车牌不建议进行直方图均衡化！
                if bins==-1 
                    PositionI1_gray=PositionI1_gray;
                else
                    PositionI1_gray = histeq(PositionI1_gray,bins);
                end

                cla(app.ResultAxesArray(9));
                imshow(PositionI1_gray, 'Parent', app.ResultAxesArray(9));
                title(app.ResultAxesArray(9), ['直方图均衡化 bins=',num2str(bins)]);
                %% 精确定位-去除两侧边框干扰
                c_max=double(max(max(PositionI1_gray)));
                c_min=double(min(min(PositionI1_gray)));
                T=round(c_max-(c_max-c_min)/3); %T为二值化的阈值
                PositionI1_gray=im2bw(PositionI1_gray,T/256);

                cla(app.ResultAxesArray(10));
                imshow(PositionI1_gray, 'Parent', app.ResultAxesArray(10));
                title(app.ResultAxesArray(10), ''); 

                % 如果是白底、绿底、黄底车牌需要对二值图像进行取反
                if strcmp(detectedColor, '白底（警用）') || strcmp(detectedColor, '绿底（新能源）') || strcmp(detectedColor, '黄底')
                    PositionI1_gray = ~PositionI1_gray; % 取反操作
                end
    
                [r,s] = size(PositionI1_gray); % [行,列]
                PostionI2_pre = double(PositionI1_gray);
                X2=zeros(1,s);%产生1行s列全零数组
                for i=1:r
                    for j=1:s
                        if(PostionI2_pre(i,j)==1)
                            X2(1,j)= X2(1,j)+1;%白色像素点统计
                        end
                    end
                end
                [temp,MaxX]=max(X2);
    
                % 去除左侧边框干扰
                [g,h] = size(PostionI2_pre);
                leftWidth=0;rightWidth=0;
                widthThreshold=app.BorderWidthThreshold.Value;

                while sum(PostionI2_pre(:,leftWidth+1))~=0
                    leftWidth=leftWidth+1;
                end
                if leftWidth<widthThreshold   % 认为是左侧干扰
                    PostionI2_pre(:,[1:leftWidth])=0;
                    PostionI2_pre=CutFunc(PostionI2_pre); %值为零的点会被切割
                end
                % subplot(2,2,3),imshow(PostionI2_pre),title('去除左侧边框的二值车牌图像')
    
                % 去除右侧边框干扰
                [e,f]=size(PostionI2_pre); % 再次获取图像大小
                d=f;
                while sum(PostionI2_pre(:,d-1))~=0
                    rightWidth=rightWidth+1;
                    d=d-1;
                end
                if rightWidth<widthThreshold   % 认为是右侧干扰
                    PostionI2_pre(:,(f-rightWidth):f)=0;
                    PostionI2_pre=CutFunc(PostionI2_pre); %值为零的点会被切割
                end

                PositionI2_pre_f = bwareaopen(PostionI2_pre,20); % 形态学滤波处理

                cla(app.ResultAxesArray(10));
                imshow(PositionI2_pre_f, 'Parent', app.ResultAxesArray(10));
                title(app.ResultAxesArray(10), '精确定位的二值结果'); 

                %% 均值滤波处理
                h = fspecial('average', [3 3]); % 创建 3x3 的均值滤波核
                PositionI2_pre_f = imfilter(PositionI2_pre_f, h, 'replicate'); % 应用滤波

                % h = fspecial('gaussian', [3 3], 0.5); % 创建 3x3 高斯核，标准差为 0.5
                % PositionI2_pre_f = imfilter(PositionI2_pre_f, h, 'replicate'); % 应用滤波

                cla(app.ResultAxesArray(11));
                imshow(PositionI2_pre_f, 'Parent', app.ResultAxesArray(11));
                title(app.ResultAxesArray(11), '均值滤波'); 

                %% 干扰像素块移除

                % cla(app.ResultAxesArray(10));
                % imshow(PositionI2_pre_f, 'Parent', app.ResultAxesArray(10));
                % title(app.ResultAxesArray(10), '选择性取反处理'); 

                cc = bwconncomp(PositionI2_pre_f); 
                stats = regionprops(cc, 'BoundingBox'); % 获取每个连通域的边界框信息
                
                % 初始化一个逻辑数组用于保留目标区域
                filteredImage = false(size(PositionI2_pre_f)); 
                
                % 设置最小高度和宽度
                minHeight = app.MinSizeEditHeight.Value; % 所需的最小高度
                minWidth = app.MinSizeEditWidth.Value;  % 所需的最小宽度
                
                % 遍历每个连通域，检查其高度和宽度
                for i = 1:cc.NumObjects
                    boundingBox = stats(i).BoundingBox; % 当前连通域的边界框 [x, y, width, height]
                    if boundingBox(3) >= minWidth || boundingBox(4) >= minHeight
                        % 如果宽度和高度中其一满足条件，则保留该连通域
                        filteredImage(cc.PixelIdxList{i}) = true;
                    end
                end
                
                % 更新处理后的图像
                PositionI2_pre_f = filteredImage;

                cla(app.ResultAxesArray(12));
                imshow(PositionI2_pre_f, 'Parent', app.ResultAxesArray(12));
                title(app.ResultAxesArray(12), '干扰像素块移除'); 

                %% 字符分割
                CutI_pre = double(PositionI2_pre_f);

                [p,q]=size(CutI_pre);
                X3=zeros(1,q);%产生1行q列全零数组
                for j=1:q
                    for i=1:p
                       if(CutI_pre(i,j)==1) 
                           X3(1,j)=X3(1,j)+1;
                       end
                    end
                end

                Px0=q; % 字符右侧限
                Px1=q; % 字符左侧限

                % 绿牌有8位
                if strcmp(detectedColor, '绿底（新能源）')
                    for i=1:7
                        while((X3(1,Px0)<3)&&(Px0>0))
                           Px0=Px0-1;
                        end
                        Px1=Px0;
                        disp(size(Px1));
                        while(((X3(1,Px1)>=3))&&(Px1>0)||((Px0-Px1)<15))
                            Px1=Px1-1;
                        end
                        CutI=PositionI2_pre_f(:,Px1:Px0,:);
    
                        figure(1);
                        subplot(1,8,9-i);
                        imshow(CutI);
    
                        ii=int2str(9-i);
                        imwrite(CutI,strcat(ii,'.jpg'));% 保存字符图像。
                        Px0=Px1;
                    end
    
                    % 特殊处理汉字字符
                    PX3=Px1;%字符1右侧限
                    while((X3(1,PX3)<3)&&(PX3>0))
                           PX3=PX3-1;
                    end
                    HanziPos=PositionI2_pre_f(:,1:PX3,:);
                    subplot(1,8,1);imshow(HanziPos);
                    imwrite(HanziPos,'1.jpg');

                else
                    for i=1:6
                        while((X3(1,Px0)<3)&&(Px0>0))
                           Px0=Px0-1;
                        end
                        Px1=Px0;
                        disp(size(Px1));
                        while(((X3(1,Px1)>=3))&&(Px1>0)||((Px0-Px1)<15))
                            Px1=Px1-1;
                        end
                        CutI=PositionI2_pre_f(:,Px1:Px0,:);
    
                        figure(1);
                        subplot(1,7,8-i);
                        imshow(CutI);
    
                        ii=int2str(8-i);
                        imwrite(CutI,strcat(ii,'.jpg'));% 保存字符图像。
                        Px0=Px1;
                    end
    
                    % 特殊处理汉字字符
                    PX3=Px1;%字符1右侧限
                    while((X3(1,PX3)<3)&&(PX3>0))
                           PX3=PX3-1;
                    end
                    HanziPos=PositionI2_pre_f(:,1:PX3,:);
                    subplot(1,7,1);imshow(HanziPos);
                    imwrite(HanziPos,'1.jpg');
                end

                %% 字符分割（基于垂直投影，优化逻辑）
                % CutI_pre = double(PositionI2_pre_f);  % 保持一致
                % 
                % [p, q] = size(CutI_pre);
                % X3 = sum(CutI_pre, 1);  % 列投影，统计每列白像素数
                % 
                % % 设定一个自适应阈值，判断空白间隔
                % project_thresh = max(X3) * 0.1;  % 10% 投影强度认为是空白
                % 
                % % 标记切割点
                % in_char = false;
                % start_idx = 1;
                % char_list = {};  % 保存字符图像
                % 
                % for j = 1:q
                %     if ~in_char && X3(j) > project_thresh
                %         in_char = true;
                %         start_idx = j;
                %     elseif in_char && (X3(j) <= project_thresh || j == q)
                %         end_idx = j - 1;
                %         if (end_idx - start_idx) >= 5  % 字符宽度限制，过滤干扰
                %             char_img = CutI_pre(:, start_idx:end_idx);
                %             char_list{end+1} = char_img;
                %         end
                %         in_char = false;
                %     end
                % end
                % 
                % % 根据字符数调整（可选：限制最大数量）
                % max_chars = 7;
                % if length(char_list) > max_chars
                %     char_list = char_list(1:max_chars);
                % end
                % 
                % % 显示并保存字符图像
                % for k = 1:length(char_list)
                %     subplot(1, max_chars, k);
                %     imshow(char_list{k});
                %     imwrite(char_list{k}, strcat(num2str(k), '.jpg'));
                % end
                % 
                % % 保留变量名不变
                % PositionI2_pre_f = logical(CutI_pre);  % 确保变量类型仍为二值图像

                %% 车牌字符识别
                %% 识别切割出的字符，限制尺寸 
                Char1 = imresize(imread('1.jpg'), [160 80], 'bilinear'); 
                Char2 = imresize(imread('2.jpg'), [160 80], 'bilinear');
                Char3 = imresize(imread('3.jpg'), [160 80], 'bilinear');
                Char4 = imresize(imread('4.jpg'), [160 80], 'bilinear');
                Char5 = imresize(imread('5.jpg'), [160 80], 'bilinear');
                Char6 = imresize(imread('6.jpg'), [160 80], 'bilinear');
                Char7 = imresize(imread('7.jpg'), [160 80], 'bilinear');
                if strcmp(detectedColor, '绿底（新能源）')
                    Char8 = imresize(imread('8.jpg'), [160 80], 'bilinear');
                end

                % 进行二值化
                Char1=im2bw(Char1, graythresh(im2gray(Char1)));
                Char2=im2bw(Char2, graythresh(im2gray(Char2)));
                Char3=im2bw(Char3, graythresh(im2gray(Char3)));
                Char4=im2bw(Char4, graythresh(im2gray(Char4)));
                Char5=im2bw(Char5, graythresh(im2gray(Char5)));
                Char6=im2bw(Char6, graythresh(im2gray(Char6)));
                Char7=im2bw(Char7, graythresh(im2gray(Char7)));
                if strcmp(detectedColor, '绿底（新能源）')
                    Char8 = im2bw(Char8, graythresh(im2gray(Char8)));
                end
                
                %% 存储各种字符模板
                Hanzi = Hanziread(imread('Templates\川.jpg'), imread('Templates\赣.jpg'), ...
                  imread('Templates\贵.jpg'), imread('Templates\黑.jpg'), ...
                  imread('Templates\吉.jpg'), imread('Templates\冀.jpg'), ...
                  imread('Templates\津.jpg'), imread('Templates\晋.jpg'), ...
                  imread('Templates\京.jpg'), imread('Templates\辽.jpg'), ...
                  imread('Templates\鲁.jpg'), imread('Templates\蒙.jpg'), ...
                  imread('Templates\闽.jpg'), imread('Templates\宁.jpg'), ...
                  imread('Templates\陕.jpg'), imread('Templates\苏.jpg'), ...
                  imread('Templates\皖.jpg'), imread('Templates\湘.jpg'), ...
                  imread('Templates\豫.jpg'), imread('Templates\粤.jpg'), ...
                  imread('Templates\浙.jpg'));

                LetterDigital = LetterDigitalread(imread('Templates\0.jpg'), imread('Templates\1.jpg'), imread('Templates\2.jpg'), imread('Templates\3.jpg'), imread('Templates\4.jpg'), ...
                   imread('Templates\5.jpg'), imread('Templates\6.jpg'), imread('Templates\7.jpg'), imread('Templates\8.jpg'), imread('Templates\9.jpg'), ...
                   imread('Templates\A.jpg'), imread('Templates\B.jpg'), imread('Templates\C.jpg'), imread('Templates\D.jpg'), imread('Templates\E.jpg'), ...
                   imread('Templates\F.jpg'), imread('Templates\G.jpg'), imread('Templates\H.jpg'), imread('Templates\J.jpg'), ...
                   imread('Templates\K.jpg'), imread('Templates\L.jpg'), imread('Templates\M.jpg'), imread('Templates\N.jpg'), ...
                   imread('Templates\P.jpg'), imread('Templates\Q.jpg'), imread('Templates\R.jpg'), imread('Templates\S.jpg'), imread('Templates\T.jpg'), ...
                   imread('Templates\U.jpg'), imread('Templates\V.jpg'), imread('Templates\W.jpg'), imread('Templates\X.jpg'), imread('Templates\Y.jpg'), ...
                   imread('Templates\Z.jpg'));

                Letter = Letterread(imread('Templates\A.jpg'), imread('Templates\B.jpg'), imread('Templates\C.jpg'), imread('Templates\D.jpg'), ...
                   imread('Templates\E.jpg'), imread('Templates\F.jpg'), imread('Templates\G.jpg'), imread('Templates\H.jpg'),  ...
                   imread('Templates\J.jpg'), imread('Templates\K.jpg'), imread('Templates\L.jpg'), imread('Templates\M.jpg'), imread('Templates\N.jpg'), ...
                   imread('Templates\P.jpg'), imread('Templates\Q.jpg'), imread('Templates\R.jpg'), imread('Templates\S.jpg'), ...
                   imread('Templates\T.jpg'), imread('Templates\U.jpg'), imread('Templates\V.jpg'), imread('Templates\W.jpg'), imread('Templates\X.jpg'), ...
                   imread('Templates\Y.jpg'), imread('Templates\Z.jpg'));

                Digital = Digitalread(imread('Templates\0.jpg'), imread('Templates\1.jpg'), imread('Templates\2.jpg'), imread('Templates\3.jpg'), imread('Templates\4.jpg'), ...
                   imread('Templates\5.jpg'), imread('Templates\6.jpg'), imread('Templates\7.jpg'), imread('Templates\8.jpg'), imread('Templates\9.jpg'));

                %% 字符识别
                t=1;
                Char1Res = HanziRecognize(Hanzi,Char1); RecognizeRes(1,t) = Char1Res; t=t+1;
                Char2Res = LetterRecognize(Letter,Char2); RecognizeRes(1,t) = Char2Res; t=t+1;
                Char3Res = LetterDigitalRecognize(LetterDigital,Char3); RecognizeRes(1,t) = Char3Res; t=t+1;
                Char4Res = LetterDigitalRecognize(LetterDigital,Char4); RecognizeRes(1,t) = Char4Res; t=t+1;
                Char5Res = LetterDigitalRecognize(LetterDigital,Char5); RecognizeRes(1,t) = Char5Res; t=t+1;
                Char6Res = LetterDigitalRecognize(LetterDigital,Char6); RecognizeRes(1,t) = Char6Res; t=t+1;
                
                % 如果是白底，第7位字符一定为‘警’（小小的trick）
                if strcmp(detectedColor, '白底（警用）')
                    RecognizeRes(1,t) = '警';
                else
                    Char7Res = LetterDigitalRecognize(LetterDigital,Char7); RecognizeRes(1,t) = Char7Res; t=t+1;
                    if strcmp(detectedColor, '绿底（新能源）')
                        Char8Res = LetterDigitalRecognize(LetterDigital,Char8); RecognizeRes(1,t) = Char8Res; 
                    end
                end
                
                %% 输出结果
                % 创建消息框
                h = msgbox(['车牌号：', RecognizeRes, newline, '这是一张', detectedColor, '车牌。'], '识别结果');
                
                % 获取消息框的 Figure 对象句柄
                msgboxHandle = findobj(h, 'Type', 'figure');
                
                % 获取文本控件和按钮控件句柄
                textHandle = findobj(h, 'Type', 'text');      % 文本句柄
                buttonHandle = findobj(h, 'Style', 'pushbutton'); % 按钮句柄
                
                % 设置消息框的大小和位置
                newWidth = 300;  % 消息框宽度
                newHeight = 150; % 消息框高度
                screenSize = get(0, 'ScreenSize'); % 获取屏幕尺寸
                newX = (screenSize(3) - newWidth) / 2; % 消息框居中X坐标
                newY = (screenSize(4) - newHeight) / 2; % 消息框居中Y坐标
                set(msgboxHandle, 'Position', [newX, newY, newWidth, newHeight]);
                
                % 调整文本控件位置和字体大小
                textPosition = get(textHandle, 'Position'); % 获取文本控件的位置
                textPosition(1) = newWidth / 2 - textPosition(3) / 2; % 居中调整X坐标
                textPosition(2) = newHeight - 70; % 调整文本的Y坐标 (靠近顶部)
                set(textHandle, 'Position', textPosition); % 应用新的文本位置
                set(textHandle, 'HorizontalAlignment', 'center'); % 文本水平居中
                set(textHandle, 'FontSize', 12); % 设置文本字体大小
                
                % 调整按钮控件位置
                buttonPosition = get(buttonHandle, 'Position'); % 获取按钮控件的位置
                buttonPosition(1) = newWidth / 2 - buttonPosition(3) / 2; % 居中调整按钮X坐标
                buttonPosition(2) = 20; % 调整按钮的Y坐标 (靠近底部)
                set(buttonHandle, 'Position', buttonPosition); % 应用新的按钮位置

                % 存储日志
                fid=fopen('Data.csv','a+','n','UTF-8');
                fprintf(fid, '%s,%s\r\n', RecognizeRes, datestr(now));
                fclose(fid);

            catch ME
                errorMessage = getReport(ME, 'extended', 'hyperlinks', 'off');
                uialert(app.UIFigure, ['处理中出错，可能是图像并未被正确分割  o(╥﹏╥)o',newline,'你可以尝试【更换边缘检测的算子类型】或【跳过直方图均衡化步骤】后重试！如果更换后仍然出错，那么可能就是无法处理该图像了  o(╥﹏╥)o' , newline, '详细错误信息：',newline, errorMessage], '处理中出错');
            end
        end
    end


    %% 下面是GUI页面布局 

    methods (Access = private)
        function createComponents(app)
            screenSize = get(0, 'ScreenSize'); % 返回屏幕的宽、高和起始位置
            app.UIFigure = uifigure('Name', 'License Plate Recognition', ...
                'Position', [1, 1, screenSize(3), screenSize(4)]);

            mainLayout = uigridlayout(app.UIFigure, [4, 1]);  % 行数为4，留出按钮行
            mainLayout.RowHeight = {'0.2x', '0.4x', 40, '0.4x'};  % 第3行为固定高度40像素的按钮行
            mainLayout.ColumnWidth = {'1x'};

            %% 原始图像面板
            app.OriginalImagePanel = uipanel(mainLayout, 'Title', '原始车牌图像');
            app.OriginalImagePanel.Layout.Row = 1;
            origLayout = uigridlayout(app.OriginalImagePanel, [1, 2]);
            origLayout.RowHeight = {'1x'};
            origLayout.ColumnWidth = {'1x', '1x'};

            browseLayout = uigridlayout(origLayout, [1, 2]);
            browseLayout.Layout.Row = 1;
            browseLayout.ColumnWidth = {'fit', '1x'};

            app.BrowseButton = uibutton(browseLayout, 'Text', '选择图像', ...
                'ButtonPushedFcn', @(btn,event) onBrowseButtonPushed(app));
            app.BrowseButton.Layout.Column = 1;

            app.ImagePathField = uieditfield(browseLayout, 'Editable', 'off');
            
            app.ImagePathField.Layout.Column = 2;

            app.OriginalImageAxes = uiaxes(origLayout);
            app.OriginalImageAxes.Layout.Row = 1;

            %% 参数调整总面板
            paramPanel = uipanel(mainLayout, 'Title', '参数调整');
            paramPanel.Layout.Row = 2;

            paramLayout = uigridlayout(paramPanel, [2, 3]);            
            % 设置每列等宽
            paramLayout.ColumnWidth = {'1x', '1x', '1x'};
            % 设置每行等高
            paramLayout.RowHeight = {'1x', '1x'};

            %% 灰度化权重参数
            app.AdjustmentPanel = uipanel(paramLayout, 'Title', '灰度化权重参数(全为0时使用默认rgb2gray函数)');
            app.AdjustmentPanel.Layout.Row = 1;
            app.AdjustmentPanel.Layout.Column = 1;
            adjLayout = uigridlayout(app.AdjustmentPanel, [3, 2]);
            adjLayout.ColumnWidth = {'0.3x', '0.7x'};

            app.WRLabel = uilabel(adjLayout, 'Text', 'WR:');
            app.WRLabel.Layout.Row = 1; app.WRLabel.Layout.Column = 1;
            app.WREdit = uieditfield(adjLayout, 'numeric', ...
                'Limits', [0 1], 'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 0.299),'Value',0.299);
            app.WREdit.Layout.Row = 1; app.WREdit.Layout.Column = 2;

            app.WGLabel = uilabel(adjLayout, 'Text', 'WG:');
            app.WGLabel.Layout.Row = 2; app.WGLabel.Layout.Column = 1;
            app.WGEdit = uieditfield(adjLayout, 'numeric', ...
                'Limits', [0 1], 'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 0.587),'Value',0.587);
            app.WGEdit.Layout.Row = 2; app.WGEdit.Layout.Column = 2;

            app.WBLabel = uilabel(adjLayout, 'Text', 'WB:');
            app.WBLabel.Layout.Row = 3; app.WBLabel.Layout.Column = 1;
            app.WBEdit = uieditfield(adjLayout, 'numeric', ...
                'Limits', [0 1], 'ValueChangedFcn',@(src, event) app.onEditValueChanged(src, event, 0.114),'Value',0.114);
            app.WBEdit.Layout.Row = 3; app.WBEdit.Layout.Column = 2;

            %% 中值滤波面板
            app.MedianFilterPanel = uipanel(paramLayout, 'Title', '中值滤波去噪模板设定');
            app.MedianFilterPanel.Layout.Row = 1;
            app.MedianFilterPanel.Layout.Column = 2;
            filterLayout = uigridlayout(app.MedianFilterPanel, [1, 2]);

            app.FilterSizeLabel = uilabel(filterLayout, 'Text', '模板尺寸M:');
            app.FilterSizeEdit_M = uieditfield(filterLayout, 'numeric', ...
                'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 3),'Value',3);
            app.FilterSizeLabel = uilabel(filterLayout, 'Text', '模板尺寸N:');
            app.FilterSizeEdit_N = uieditfield(filterLayout, 'numeric', ...
                'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 3),'Value',3);

            %% 边缘检测算子选择面板
            app.EdgeTypePanel = uipanel(paramLayout, 'Title', '边缘检测设定');
            app.EdgeTypePanel.Layout.Row = 1;
            app.EdgeTypePanel.Layout.Column = 3;
            edgeTypeLayout = uigridlayout(app.EdgeTypePanel,[1,1]);

            app.EdgeTypeLabel = uilabel(edgeTypeLayout, 'Text', '边缘检测算子选择(参数默认)');
            app.EdgeTypeDropDown  = uidropdown(edgeTypeLayout, ...
                'Items', {'Sobel', 'Roberts', 'Canny', 'Prewitt', 'Log'}, ...
                'Position', [200 130 150 22], ...   
                'FontSize', 13);

            %% 形态学处理面板
            app.MorphologyPanel = uipanel(paramLayout, 'Title', '膨胀结构元素尺寸(矩形)');
            app.MorphologyPanel.Layout.Row = 1;
            app.MorphologyPanel.Layout.Column = 4;
            morphologyLayout = uigridlayout(app.MorphologyPanel, [1, 2]);

            app.MorphologyLabel = uilabel(morphologyLayout, 'Text', '模板尺寸M:');
            app.MorphologyEdit_M = uieditfield(morphologyLayout, 'numeric', ...
                'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 25),'Value',25);
            app.MorphologyLabel = uilabel(morphologyLayout, 'Text', '模板尺寸N:');
            app.MorphologyEdit_N = uieditfield(morphologyLayout, 'numeric', ...
                'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 25),'Value',25);

            %% 像素移除面板
            app.PixelRemovalPanel = uipanel(paramLayout, 'Title', '像素块移除临界设定');
            app.PixelRemovalPanel.Layout.Row = 2;
            app.PixelRemovalPanel.Layout.Column = 1;
            pixelLayout = uigridlayout(app.PixelRemovalPanel, [1, 1]);

            app.NoiseThresholdLabel = uilabel(pixelLayout, 'Text', '面积临界值:');
            app.NoiseThresholdEdit = uieditfield(pixelLayout, 'numeric', ...
                'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 2000),'Value',2000);

            %% 直方图均衡化面板
            app.HistogramPanel = uipanel(paramLayout, 'Title', '直方图均衡化bins设定');
            app.HistogramPanel.Layout.Column = 2;
            app.HistogramPanel.Layout.Column = 2;
            histogramLayout = uigridlayout(app.HistogramPanel,[1,1]);

            app.HistogramLabel = uilabel(histogramLayout, "Text", '输入-1跳过该步骤，对绿/蓝牌建议执行');
            app.HistogramEdit = uieditfield(histogramLayout ,"numeric", ...
                'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 256), 'Value',2);

            %% 最小尺寸二值像素块移除面板
            app.MinSizePanel = uipanel(paramLayout, 'Title', '二值像素块移除尺寸设定');
            app.MinSizePanel.Layout.Row = 2;
            app.MinSizePanel.Layout.Column = 3;
            minSizeLayout = uigridlayout(app.MinSizePanel, [1, 2]);

            app.MinSizeLabel = uilabel(minSizeLayout, 'Text', '最小高度:');
            app.MinSizeEditHeight = uieditfield(minSizeLayout, 'numeric', ...
                'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 6),'Value',6);
            app.MinSizeLabel = uilabel(minSizeLayout, 'Text', '最小宽度:');
            app.MinSizeEditWidth = uieditfield(minSizeLayout, 'numeric', ...
                'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 6),'Value',6);

            %% 边框移除面板
            app.BorderRemovePanel = uipanel(paramLayout,"Title",'边框移除阈值设定');
            app.BorderRemovePanel.Layout.Row=2;
            app.BorderRemovePanel.Layout.Column=4;
            borderLayout = uigridlayout(app.BorderRemovePanel,[1,1]);

            app.BorderRemoveLabel = uilabel(borderLayout,"Text",'移除宽度阈值');
            app.BorderWidthThreshold = uieditfield(borderLayout,'numeric', ...
                'ValueChangedFcn', @(src, event) app.onEditValueChanged(src, event, 5),'Value',5);

            %% 开始处理按钮
            app.StartProcessButton = uibutton(mainLayout, 'Text', '点击此处开始处理', ...
                'FontSize', 16, ...
                'ButtonPushedFcn', @(btn,event) onStartProcessButtonPushed(app));
            app.StartProcessButton.Layout.Row = 3;
            app.StartProcessButton.Layout.Column = 1;

            %% 结果总面板
            app.ResultsPanel = uipanel(mainLayout, 'Title', '处理结果');
            app.ResultsPanel.Layout.Row = 4;
            
            % 网格布局
            resultLayout = uigridlayout(app.ResultsPanel, [2, 6]);
            resultLayout.RowHeight = {'1x', '1x'}; % 每行均分
            resultLayout.ColumnWidth = {'1x', '1x', '1x', '1x', '1x', '1x'}; % 每列均分
            
            % 创建 uiaxes 并放置到网格中
            for i = 1:12
                app.ResultAxesArray(i) = uiaxes(resultLayout);
                app.ResultAxesArray(i).Layout.Row = ceil(i / 6); % 每行
                app.ResultAxesArray(i).Layout.Column = mod(i-1, 6) + 1; % 按列排列
            end
        end
    end

    methods (Access = public)
        function app = LicensePlateRecognitionApp()
            createComponents(app);
        end
    end
end
