function Letter = Letterread(s10,s11,s12,s13,s14,s15,s16,s17,s18,s19,s20,...
                              s21,s22,s23,s24,s25,s26,s27,s28,s29,s30,...
                              s31,s32,s33,s34)

%1-5 ABCDE 6-10FGHJK 11-15 LMNPQ 16-20 RSTUV 21-24 WXYZ
Letter(:,:,1)   =imresize(im2bw(s10,graythresh(im2gray(s10))),[160 80],'bilinear');
Letter(:,:,2)   =imresize(im2bw(s11,graythresh(im2gray(s11))),[160 80],'bilinear');
Letter(:,:,3)   =imresize(im2bw(s12,graythresh(im2gray(s12))),[160 80],'bilinear');
Letter(:,:,4)   =imresize(im2bw(s13,graythresh(im2gray(s13))),[160 80],'bilinear');
Letter(:,:,5)   =imresize(im2bw(s14,graythresh(im2gray(s14))),[160 80],'bilinear');
Letter(:,:,6)   =imresize(im2bw(s15,graythresh(im2gray(s15))),[160 80],'bilinear');
Letter(:,:,7)   =imresize(im2bw(s16,graythresh(im2gray(s16))),[160 80],'bilinear');
Letter(:,:,8)   =imresize(im2bw(s17,graythresh(im2gray(s17))),[160 80],'bilinear');
Letter(:,:,9)   =imresize(im2bw(s18,graythresh(im2gray(s18))),[160 80],'bilinear');
Letter(:,:,10)  =imresize(im2bw(s19,graythresh(im2gray(s19))),[160 80],'bilinear');
Letter(:,:,11)  =imresize(im2bw(s20,graythresh(im2gray(s20))),[160 80],'bilinear');
Letter(:,:,12)  =imresize(im2bw(s21,graythresh(im2gray(s21))),[160 80],'bilinear');
Letter(:,:,13)  =imresize(im2bw(s22,graythresh(im2gray(s22))),[160 80],'bilinear');
Letter(:,:,14)  =imresize(im2bw(s23,graythresh(im2gray(s23))),[160 80],'bilinear');
Letter(:,:,15)  =imresize(im2bw(s24,graythresh(im2gray(s24))),[160 80],'bilinear');
Letter(:,:,16)  =imresize(im2bw(s25,graythresh(im2gray(s25))),[160 80],'bilinear');
Letter(:,:,17)  =imresize(im2bw(s26,graythresh(im2gray(s26))),[160 80],'bilinear');
Letter(:,:,18)  =imresize(im2bw(s27,graythresh(im2gray(s27))),[160 80],'bilinear');
Letter(:,:,19)  =imresize(im2bw(s28,graythresh(im2gray(s28))),[160 80],'bilinear');
Letter(:,:,20)  =imresize(im2bw(s29,graythresh(im2gray(s29))),[160 80],'bilinear');
Letter(:,:,21)  =imresize(im2bw(s30,graythresh(im2gray(s30))),[160 80],'bilinear');
Letter(:,:,22)  =imresize(im2bw(s31,graythresh(im2gray(s31))),[160 80],'bilinear');
Letter(:,:,23)  =imresize(im2bw(s32,graythresh(im2gray(s32))),[160 80],'bilinear');
Letter(:,:,24)  =imresize(im2bw(s33,graythresh(im2gray(s33))),[160 80],'bilinear');
end