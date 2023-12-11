%% Apple
%% Selección de imágenes de entrenamiento
apple1=imread('14.jpg');
apple2=imread('51.jpg');
apple3=imread('24.jpg');
apple4=imread('27.jpg');
figure, ax=axes; imshow(apple1), title(ax, 'Apple 1')
figure, ax=axes; imshow(apple2), title(ax, 'Apple 2')
figure, ax=axes; imshow(apple3), title(ax, 'Apple 3')
figure, ax=axes; imshow(apple4), title(ax, 'Apple 4')

%% Probamos histogramas
Nbins=16;
h1=histogram_full(apple1, Nbins);
h2=histogram_full(apple2, Nbins);
h3=histogram_full(apple3, Nbins);
h4=histogram_full(apple4, Nbins);

sim=zeros(3,1);
aux=min(h1,h2);
sim(1)=sum(aux(:));
aux=min(h1,h3);
sim(2)=sum(aux(:));
aux=min(h1,h4);
sim(3)=sum(aux(:));

figure, ax=axes; bar(sim), title(ax, 'Resultado')

%% Dirección de los gradientes
im=double(apple1);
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

mod=sqrt(Gx.^2+Gy.^2);
mask=mod>40;

dir3=dir2;
dir3(~mask)=255;
figure, ax=axes; imshow(dir3, []), title(ax, 'Dirección de los gradientes importantes')
colormap hsv
colorbar

h2=imhist(dir3);
figure, ax=axes; plot(h2(1:254)), title(ax, 'Histograma de direcciones limpio (Histograma de orientaciones)')

%% HOGs
im=double(apple1);
[hog_1,vis_1]=extractHOGFeatures(im,'CellSize',[8,8]);
figure, ax=axes; plot(vis_1), title(ax, 'Cell 8x8')

[hog_2,vis_2]=extractHOGFeatures(im,'CellSize',[16,16]);
figure, ax=axes; plot(vis_2), title(ax, 'Cell 16x16')

[hog_3,vis_3]=extractHOGFeatures(im,'CellSize',[64,64]);
figure, ax=axes; plot(vis_3), title(ax, 'Cell 64x64')
figure, ax=axes; bar(hog_3), title(ax, 'Hog')

%% Circunferencias??

% Sacamos el contorno
cont=edge(apple1,'canny');
figure, ax=axes; imshow(cont), title(ax, 'Contornos de canny')

% Calculamos circunferencias más repetidas
[files, cols]=find(cont);
[rim,cim]=size(im);
t_hough=zeros(size(im));
for i=1:size(files)
    fila=files(i);
    col=cols(i);
    r=58;
    for a=max(fila-r,1):min(fila+r,rim)
        b = round(-sqrt(r^2 - (fila-a)^2) + col); % raiz cuadrada negativa
        if (b >= 1 && b <= cim)
            t_hough(a,b) = t_hough(a,b) + 1;
        end
        b = round(sqrt(r^2 - (fila-a)^2) + col); % raiz cuadrara positiva 
        if (b >= 1 && b <= cim)
            t_hough(a,b) = t_hough(a,b) + 1;
        end
    end
end

figure, ax=axes; mesh(t_hough), title(ax, 'Transformada de Hough')
[cy,cx]=find(t_hough==max(t_hough(:)));
figure, ax=axes; imshow(im), title(ax, 'Circunferencia más repetida')
hold on
viscircles([cx,cy],58,'Edgecolor','g');

%% Declaración de funciones
function histo = histo2D_double(im,NBins)
    histo = zeros(NBins,NBins);
    [rows, cols, k] = size(im);
    for i = 1:rows 
        for j = 1:cols
            r = floor(im(i,j,1)*(NBins-1)) + 1; % + 1 por si es puramente negro
            g = floor(im(i,j,2)*(NBins-1)) + 1;
            histo(r,g) = histo(r,g) + 1;
        end
    end
    histo = histo ./(rows*cols);
end

function histo_full = histogram_full(im, Nbins)
    im=double(im);
    im=double(im)./(im(:,:,1)+im(:,:,2)+im(:,:,3)+1);
    figure, ax=axes; imshow(im), title(ax, 'Imagen normalizada')
    histo_full=histo2D_double(im,Nbins);
    histo_full=imgaussfilt(histo_full,1);
end