%% Definimos las imágenes
im=imread("toycars1.png");
im2=imread("toycars2.png");
im3=imread("toycars3.png");
subplot(1,3,1),imshow(im)
subplot(1,3,2),imshow(im2)
subplot(1,3,3),imshow(im3)


%% Creamos imágenes diferencia
res1=imabsdiff(im,im2);
res2=imabsdiff(im,im3);
figure
subplot(1,2,1),imshow(res1)
subplot(1,2,2),imshow(res2)

%% Ejercicio producto de convolución
im=ones(256);
im(1:128,1:128)=0;
im(129:256,129:256)=0;
figure,ax=axes;imshow(im),title(ax,'imatge entrada 2d')
figure,ax=axes;mesh(im),title(ax,'imatge entrada 3d')

%% Creamos kernel de convolución
kernel=[0,1,0;1,2,1;0,1,0]/6;

%% Aplicamos el producto de convolución
[r,c]=size(im);
[rk,ck]=size(kernel); 
dr=floor(rk/2);
dc=floor(ck/2);
im_aux=zeros(r+dr*2,c+dc*2);
im_aux((1+dr):(r+dr),(1+dc):(c+dc))=im;

for i = 1 : r
    for j = 1 : c
        %calculamos zona de calculo
        zona=im_aux(i:i+rk-1,j:j+ck-1);
        % Producto escalar y almacenamos resultado
        im_res(i,j)=sum(sum(zona.*kernel));
    end
end
figure, ax=axes; imshow(im_res),title(ax,'Imagen resultado 2D')
figure, ax=axes; mesh(im_res),title(ax, 'Imagen resultado 3D')

%% Ejercicio parecido
kernel2=ones(31)/31/31;
res2=imfilter(im,kernel2);
figure, ax=axes; imshow(res2),title(ax, 'Convolución 31x31')

%% Solucionamos los bordes
res3=imfilter(im,kernel2,'replicate');
figure, ax=axes; imshow(res3),title(ax, 'Convolución padding replicado')

%% Otra posible solución
resultado = conv2(double(im), kernel2, 'same');
figure, ax=axes; imshow(resultado),title(ax, 'Usando conv2 - no sirve')

%% Creamos kernel Gaussiano
h=fspecial("gaussian",7,2);
figure, ax=axes;mesh(h), title(ax,'Kernel Gaussiano')
im=imread('gull.tif');

%% Añadimos ruido gaussiano a la imagem
img=imnoise(im,'gaussian');
figure, ax=axes; imshow(img),title(ax, 'Ruido gaussiano');

%% Filtrado gaussiano
res=imfilter(double(img),h);
figure, ax=axes; imshow(res,[]),title(ax, 'Filtro gaussiano');

%% Añadimos ruido 'salt & pepper' a la imagem
imsp=imnoise(im,'salt & pepper', 0.33);
figure, ax=axes; imshow(imsp),title(ax, 'Ruido s&p');

%% Filtrado gaussiano
res2=imfilter(double(imsp),h);
figure, ax=axes; imshow(res2,[]),title(ax, 'Filtro gaussiano');