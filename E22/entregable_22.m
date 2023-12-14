%% Cargamos imagen
im=imread('gear.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen original')

%% 1. Sacamos dirección de los gradientes (calculo de las derivadas)
im=double(im);
sob=fspecial('sobel')/4;
Gx=imfilter(im,sob);
figure, ax=axes; imshow(Gx, []), title(ax, 'Derivada horizontal')
Gy=imfilter(im,sob');
figure, ax=axes; imshow(Gy, []), title(ax, 'Derivada vertical')

%% 2. Computamos productos de las derivadas
Gx2=Gx.^2;
Gy2=Gy.^2;
Gxy=Gx.*Gy;

%% 3. Computamos sumatorios
kernel=ones(5,5);
sGx2=imfilter(Gx2,kernel,'replicate');
sGy2=imfilter(Gy2,kernel,'replicate');
sGxy=imfilter(Gxy,kernel,'replicate');

%% Calculamos la fórmula
k=0.04;
r=((sGx2.*sGy2)-(sGxy).^2)-k*((sGx2+sGy2).^2);

figure, ax=axes; mesh(r), title(ax, 'Resultado en 3D')
figure, ax=axes; imshow(r,[]), title(ax, 'Resultado en 2D')

%% Buscamos los vértices
rclean=imhmax(r,20);
rmax=imregionalmax(rclean);
figure, ax=axes; imshow(imfuse(im,rmax)),title(ax, 'Vértices')





