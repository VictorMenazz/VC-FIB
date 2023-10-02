%% Cargamos la imagen y le metemos ruido
im=imread('gull.tif');
imsp=imnoise(im,'salt & pepper', 0.2);
figure, ax=axes; imshow(im),title(ax,'Imagen original')
figure, ax=axes; imshow(imsp),title(ax,'Ruido s&p')

%% Probamos filtros no lineales
%% Intentamos corregir el ruido con un kernel gaussiano
h=fspecial('gaussian',7,2);
imfgaus=imfilter(imsp,h);
figure, ax=axes; imshow(imfgaus), title(ax,'Filtrado gaussiano')

%% Filtrado por mediana
imfmed=medfilt2(imsp,[5,5]);
figure, ax=axes; imshow(imfmed), title(ax,'Filtrado mediana')

%% Buscamos contorno
im=ones(256);
im(:,128:end)=0;
figure,imshow(im)
%Calculamos la derivada
res=im(:,1:end-1)-im(:,2:end); 
figure, ax=axes; imshow(res),title(ax,'Derivada en x')

%% Buscamos derivadas en x e y de la siguiente imagen
mx=[-1,0,1];
my=[1;0;-1];
im=imread('rabbit.jpg');
figure, ax=axes; imshow(im),title(ax,'Imagen original')

% Aplicamos derivada en x
im_x=imfilter(double(im),mx);
im_x=abs(im_x);
figure, ax=axes; imshow(im_x,[]),title(ax,'Contorno en x')

% Aplicamos derivada en y
im_y=imfilter(double(im),my);
im_y=abs(im_y);
figure, ax=axes; imshow(im_y,[]),title(ax,'Contorno en y')

%% Operador Sobel
Sy=fspecial('sobel')/4;
Sx=Sy';
im=double(im);
Gx=imfilter(im,Sx);
Gy=imfilter(im,Sy);
figure, ax=axes; imshow(Gx,[]),title(ax,'Gradiente x')
figure, ax=axes; imshow(Gy,[]),title(ax,'Gradiente y')

%% Sacamos contorno general con el módulo de los gradientes
mod=sqrt(Gx.^2+Gy.^2);
figure, ax=axes; imshow(mod,[]),title(ax,'Módulo del gradiente')

dir=atan2(Gy,Gx);
figure, ax=axes; imshow(dir,[]),title(ax,'Dirección del gradiente')
colormap hsv
colorbar

%% Intentamos encontrar contorno uniforme
% Lo intentamos con un treshold pero la imagen se rompe, habría que usar el
% método de canny
norm=imbinarize(mod, 22);
figure, ax=axes; imshow(norm),title(ax,'Contorno lo más perfecto posible')