function LetterDigital = LetterDigitalread(s1,s2,s3,s4,s5,s6,s7,s8,s9,s10,...
                              s11,s12,s13,s14,s15,s16,s17,s18,s19,s20,...
                              s21,s22,s23,s24,s25,s26,s27,s28,s29,s30,...
                              s31,s32,s33,s34)
%0-9            
%10-14 ABCDE 15-19FGHJK 20-24 LMNPQ 25-29 RSTUV 30-33 WXYZ 34 警
LetterDigital(:,:,1)   =imresize(im2bw(s1, graythresh(im2gray(s1))), [160 80],'bilinear');
LetterDigital(:,:,2)   =imresize(im2bw(s2, graythresh(im2gray(s2))), [160 80],'bilinear');
LetterDigital(:,:,3)   =imresize(im2bw(s3, graythresh(im2gray(s3))), [160 80],'bilinear');
LetterDigital(:,:,4)   =imresize(im2bw(s4, graythresh(im2gray(s4))), [160 80],'bilinear');
LetterDigital(:,:,5)   =imresize(im2bw(s5, graythresh(im2gray(s5))), [160 80],'bilinear');
LetterDigital(:,:,6)   =imresize(im2bw(s6, graythresh(im2gray(s6))), [160 80],'bilinear');
LetterDigital(:,:,7)   =imresize(im2bw(s7, graythresh(im2gray(s7))), [160 80],'bilinear');
LetterDigital(:,:,8)   =imresize(im2bw(s8, graythresh(im2gray(s8))), [160 80],'bilinear');
LetterDigital(:,:,9)   =imresize(im2bw(s9, graythresh(im2gray(s9))), [160 80],'bilinear');
LetterDigital(:,:,10)  =imresize(im2bw(s10,graythresh(im2gray(s10))),[160 80],'bilinear');
LetterDigital(:,:,11)  =imresize(im2bw(s11,graythresh(im2gray(s11))),[160 80],'bilinear');
LetterDigital(:,:,12)  =imresize(im2bw(s12,graythresh(im2gray(s12))),[160 80],'bilinear');
LetterDigital(:,:,13)  =imresize(im2bw(s13,graythresh(im2gray(s13))),[160 80],'bilinear');
LetterDigital(:,:,14)  =imresize(im2bw(s14,graythresh(im2gray(s14))),[160 80],'bilinear');
LetterDigital(:,:,15)  =imresize(im2bw(s15,graythresh(im2gray(s15))),[160 80],'bilinear');
LetterDigital(:,:,16)  =imresize(im2bw(s16,graythresh(im2gray(s16))),[160 80],'bilinear');
LetterDigital(:,:,17)  =imresize(im2bw(s17,graythresh(im2gray(s17))),[160 80],'bilinear');
LetterDigital(:,:,18)  =imresize(im2bw(s18,graythresh(im2gray(s18))),[160 80],'bilinear');
LetterDigital(:,:,19)  =imresize(im2bw(s19,graythresh(im2gray(s19))),[160 80],'bilinear');
LetterDigital(:,:,20)  =imresize(im2bw(s20,graythresh(im2gray(s20))),[160 80],'bilinear');
LetterDigital(:,:,21)  =imresize(im2bw(s21,graythresh(im2gray(s21))),[160 80],'bilinear');
LetterDigital(:,:,22)  =imresize(im2bw(s22,graythresh(im2gray(s22))),[160 80],'bilinear');
LetterDigital(:,:,23)  =imresize(im2bw(s23,graythresh(im2gray(s23))),[160 80],'bilinear');
LetterDigital(:,:,24)  =imresize(im2bw(s24,graythresh(im2gray(s24))),[160 80],'bilinear');
LetterDigital(:,:,25)  =imresize(im2bw(s25,graythresh(im2gray(s25))),[160 80],'bilinear');
LetterDigital(:,:,26)  =imresize(im2bw(s26,graythresh(im2gray(s26))),[160 80],'bilinear');
LetterDigital(:,:,27)  =imresize(im2bw(s27,graythresh(im2gray(s27))),[160 80],'bilinear');
LetterDigital(:,:,28)  =imresize(im2bw(s28,graythresh(im2gray(s28))),[160 80],'bilinear');
LetterDigital(:,:,29)  =imresize(im2bw(s29,graythresh(im2gray(s29))),[160 80],'bilinear');
LetterDigital(:,:,30)  =imresize(im2bw(s30,graythresh(im2gray(s30))),[160 80],'bilinear');
LetterDigital(:,:,31)  =imresize(im2bw(s31,graythresh(im2gray(s31))),[160 80],'bilinear');
LetterDigital(:,:,32)  =imresize(im2bw(s32,graythresh(im2gray(s32))),[160 80],'bilinear');
LetterDigital(:,:,33)  =imresize(im2bw(s33,graythresh(im2gray(s33))),[160 80],'bilinear');
LetterDigital(:,:,34)  =imresize(im2bw(s34,graythresh(im2gray(s34))),[160 80],'bilinear');
