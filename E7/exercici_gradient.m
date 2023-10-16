%% 1 Creamos kernel Gaussiano e imagen sintetica de medida 257x257
im=double(fspecial("gaussian",257,60));
figure, ax=axes;mesh(im), title(ax,'Imagen Campana de Gaus')
figure, imshow(im, []), title('2d')

%% Calculamos gradientes usando Sobel (vertical y horizontal)
Sy=fspecial('sobel')/4;
Sx=Sy';
Gx=imfilter(im,Sx);
Gy=imfilter(im,Sy);
[r,c]=size(Gx);
gx_resize=Gx(2:r-1,2:c-1);
gy_resize=Gy(2:r-1,2:c-1);
figure, ax=axes; imshow(gx_resize,[]),title(ax,'Gradiente x')
figure, ax=axes; imshow(gy_resize,[]),title(ax,'Gradiente y')

%% Calculamos módulo y dirección del gradiente
mod=sqrt(gx_resize.^2+gy_resize.^2);
figure, ax=axes; imshow(mod,[]),title(ax,'Módulo del gradiente')
colormap jet;
colorbar;

dir=atan2(Gy,Gx);
figure, ax=axes; imshow(dir,[]),title(ax,'Dirección del gradiente')
colormap hsv;
colorbar;
%% Calculamos histograma de la imagen de orientaciones del gradiente utilizando 360 bins
[r,c]=size(dir);
dir_norm=zeros(r,c);
for i = 1:r 
    for j = 1:c
       dir_norm(i,j)=dir(i,j)*(180/pi);
       if (dir_norm(i,j) < 0) 
           dir_norm(i,j) = dir_norm(i,j)  + 360;
       end
    end
end
h=imhist(dir_norm/360, 360);
figure, ax=axes;bar(h),title(ax, 'Histograma 360 bins')
