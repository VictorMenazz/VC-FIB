%% Cargamos imagen
im=imread('cameraman.jpg');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')

%% Sacamos dirección de los gradientes
im=double(im);
sob=fspecial('sobel')/4;
Gx=imfilter(im,sob);
Gy=imfilter(im,sob');
dir=atan2(Gy,Gx);
%Creamos imagen entre 0 y 254 para luego usar el 255 para los pixeles con
%gradiente que no nos interesan
dir2=uint8(254*(dir+pi)/2/pi);
figure, ax=axes; imshow(dir2), title(ax, 'Imagen dirección del gradiente')
colormap hsv
colorbar

%% Creamos histograma
h=imhist(dir2);
figure, ax=axes; plot(h), title(ax, 'Histograma de direcciones')
mod=sqrt(Gx.^2+Gy.^2);
figure, ax=axes; imshow(mod,[]), title(ax, 'Módulo del gradiente')

%% Eliminamos ruido
mask=mod>40;
figure, ax=axes; imshow(mask), title(ax, 'Gradientes importantes')

%% Pintamos solo la dirección de los gradientes importantes
dir3=dir2;
dir3(~mask)=255;
figure, ax=axes; imshow(dir3, []), title(ax, 'Dirección de los gradientes importantes')
colormap hsv
colorbar

%% Recalculamos de nuevo el histograma con las direcciones de los gradientes importante (HOG)
h2=imhist(dir3);
figure, ax=axes; plot(h2(1:254)), title(ax, 'Histograma de direcciones limpio (Histograma de orientaciones)')
% Descriptor que funciona muy bien y soporta la variación de la iluminación
% Se usa para detección de personas por ejemplo

%% HOGs
[hog_1,vis_1]=extractHOGFeatures(im,'CellSize',[8,8]);
figure, ax=axes; plot(vis_1), title(ax, 'Cell 8x8')

[hog_2,vis_2]=extractHOGFeatures(im,'CellSize',[16,16]);
figure, ax=axes; plot(vis_2), title(ax, 'Cell 16x16')

[hog_3,vis_3]=extractHOGFeatures(im,'CellSize',[64,64]);
figure, ax=axes; plot(vis_3), title(ax, 'Cell 64x64')
figure, ax=axes; bar(hog_3), title(ax, 'Hog')

%% Transformada de Hough
% Filtramos ruido
BW=edge(im,'canny');
figure, ax=axes; imshow(BW), title(ax, 'Contornos por canny')

% Aplicamos Hough
% H: tabla de Hough
[H, alfa, rho]=hough(BW);
figure, ax=axes; mesh(H), title(ax, 'Tabla de Hough')
figure, ax=axes; imshow(mat2gray(H),'XData',alfa,'YDATA',rho,'InitialMagnification','fit')
xlabel(ax, '\alpha')
ylabel(ax,'\rho')
axis on
axis normal

%% Buscamos la recta mas prominente de la imagen
% Cogiendo el punto máximo
[fila, col]=find(H==max(H(:)));
x=alfa(col);
y=rho(fila);
hold on
plot(x,y,'s','color','red')

%% Tres rectas más prominentes de la imagen con una función
P=houghpeaks(H,3);
x=alfa(P(:,2));
y=rho(P(:,1));
hold on
plot(x,y,'s','color','green')

%% Mostramos las lineas principales en la imagen original
im=imread('cameraman.jpg');
lines=houghlines(BW,alfa,rho,P);
figure, ax=axes; imshow(im), title(ax, 'Rectas principales')
hold on
for k=1:length(lines)
    xy=[lines(k).point1;lines(k).point2];
    plot(xy(:,1),xy(:,2),'LineWidth', 2, 'Color', 'green')
end