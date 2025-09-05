function outputI = GrayProcessing(I,wr,wg,wb)
%GrayProcessing 带权重的图像灰度化
%   输入：待处理图像，R通道权重，G通道权重，B通道权重
R = I(:,:,1);
G = I(:,:,2);
B = I(:,:,3);
% 带权重的灰度化
outputI = (wr*R+wg*G+wb*B)/3;

end