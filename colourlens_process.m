function [sim, corrected, score] = clearview_process(image, deficiency)
% Reproduces original Python matrices and uint8 truncation.
if size(image,3)==1, image=repmat(image,1,1,3); end
image=image(:,:,1:3);
if isfloat(image), image=uint8(image*255); else, image=uint8(image); end
A=[0.31399022 0.63951294 0.04649755;0.15537241 0.75789446 0.08670142;0.01775239 0.10944209 0.87256922];
switch lower(deficiency)
 case 'protanopia'
 D=[0 1.05118294 -0.05116099;0 1 0;0 0 1];
 C=[0 0 0;0.7 1 0;0.7 0 1];
 case 'deuteranopia'
 D=[1 0 0;0.9513092 0 0.04866992;0 0 1];
 C=[1 0.7 0;0 0 0;0 0.7 1];
 case 'tritanopia'
 D=[1 0 0;0 1 0;-0.86744736 1.86727089 0];
 C=[1 0 0.7;0 1 0.7;0 0 0];
 otherwise, error('Unknown deficiency');
end
h=size(image,1); w=size(image,2);
p=reshape(double(image),[],3);
s=(p/255)*(A\D*A)';
s=min(max(s,0),1);
% floor matches NumPy uint8 conversion.
sp=floor(s*255);
sim=uint8(reshape(sp,h,w,3));
result=p+(p-sp)*C';
corrected=uint8(reshape(floor(min(max(result,0),255)),h,w,3));
weights=[0.299;0.587;0.114];
v1=var(p*weights/255,1); v2=var(sp*weights/255,1);
if v1<1e-10, score=100; else, score=round(min(v2/v1,1)*100,1); end
end
