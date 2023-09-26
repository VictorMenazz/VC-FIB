%% Cargamos imagen con la se va a trabajar
im=imread('Que_es.png');
imshow(im)

%% Subimos el brillo
im2=im+200;
figure, ax=axes; imshow(im2), title(ax, 'Adding offset')

%% Aumentar contraste
im3=im*15;
figure, ax=axes; imshow(im3), title(ax, 'Contrast')

%% Hacemos negativo de la imagen original
im4=255-im3;
figure, ax=axes; imshow(im4), title(ax, 'Negativo')

%% Hacemos negativo usando una función ya creada
im5=imcomplement(im3);
figure, ax=axes; imshow(im5), title(ax, 'Negativo usando función')

%% Calculando histograma de una imagen
hist=zeros(256);
[rows, cols]= size(im);
for i = 1:rows
    for j = 1:cols
        hist(im(i,j)+1)=hist(im(i,j)+1)+1;
    end
end
figure, ax=axes;plot(hist),title(ax, 'Histogram')

%% Histograma (forma sencilla profesor)
h=imhist(im);
figure, ax=axes;plot(h),title(ax, 'Histogram - teacher')

%% Ecualizar imagen
im6=histeq(im);
figure, ax=axes; imshow(im6), title(ax, 'Imagen ecualizada')

%% Transformaciones geométricas
im=imread('lenna.tif');
figure, ax=axes; imshow(im), title(ax, 'Original')

%% Aplicamos Zoom
im2=imresize(im,0.25);
figure, ax=axes;imshow(im2),title(ax, 'Escala 1/4')

im3=imresize(im2,4);
figure, ax=axes;imshow(im3),title(ax, 'Zoom x4')

%% Aplicamos rotación
im4=imrotate(im,45);
figure, ax=axes;imshow(im4),title(ax, 'Rotación')

%% Matriz de transformación
T=affine2d([1,0,0;.5,1,0;0,0,1]);
im5=imwarp(im,T);
figure, ax=axes;imshow(im5),title(ax, 'Transfromación afin')

%% Generamos matriz de ruido
soroll=rand(size(im));
figure, ax=axes;imshow(soroll)
soroll=soroll-0.5;

%%  Creamos imagen ruidosa
im_s=double(im)+soroll*80;
figure, ax=axes;imshow(im_s,[]),title(ax, 'Imagen ruidosa')

%% Generar lenna con 20% de pixels en blanco y 20% de pixels en negro (ruido impulsional)
[rows, cols]= size(im);
im3=im;
for i = 1:rows
    for j = 1:cols
        if soroll(i,j) <= -0.3
            im3(i,j)=0;
        elseif soroll(i,j) >= 0.3
            im3(i,j)=255;
        end
    end
end
figure, ax=axes;imshow(im3),title(ax, 'Imagen(Ruido Impulsional - 20%)')

%% Segunda forma, con 10%
negro= soroll >= -0.4;
blanco= soroll >= 0.4;

im4=im + uint8(blanco*255);
im4=im4.*uint8(negro);
figure, ax=axes;imshow(im4),title(ax, 'Imagen(Ruido Impulsional - 10%)')

