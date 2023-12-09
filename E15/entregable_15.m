%% Cargamos imagen
im=imread('head.png');
im=imresize(im,1/2);
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')

%% Sacamos propiedades de la imagen
%% Area de la cabeza
area=sum(im(:))

%% Perímetro
ero=imerode(im,strel('disk',1));
cont=imsubtract(im,ero);
figure, ax=axes; imshow(cont), title(ax, 'Imagen contorno')
perim=sum(cont(:))

%% Más datos
dades=regionprops(im,'all');
circularidad=dades.Circularity
area=dades.Area
ConexHull=dades.ConvexHull;

%% Cordenadas
% Buscamos un pixel por el que comenzar
[row, col]=find(cont,1);
% E = Este
B=bwtraceboundary(cont,[row, col], 'E'); 

aux=zeros(size(im));
aux(sub2ind(size(aux),B(:,1),B(:,2)))=1;
figure, ax=axes; imshow(aux), title(ax, 'De coordenadas a imagen')

%% Obtenemos códigos de cadena a partir de las coordenadas
cc=B(2:end,:)-B(1:end-1,:);

%% Códigos de freeman
Freem=3*cc(:,1)+cc(:,2);

%% Transformada de Fourier
% Coordenadas relativas al centro de la imagen
mig=mean(B);
Bc=B-mig;
% Secuencia 
% Pasamos a vector para poder aplicar Fourier
s=Bc(:,1)+1i*Bc(:,2);
% Pasamos a frecuencias y describir en Fourier
% Fast Fourier Transform
z=fft(s); % Descriptores de fourier
figure, ax=axes; plot(abs(z)), title(ax, 'Espectro')
figure, ax=axes; plot(log(abs(z))), title(ax, 'Espectro en escala logarítmica')

% Inversa de la transformada
ss=ifft(z);
rows=round(real(ss)+mig(1));
cols=round(imag(ss)+mig(2));
aux=zeros(size(cont));
aux(sub2ind(size(aux),rows,cols))=1;
figure, ax=axes; imshow(aux), title(ax, 'Coordenadas recuperadas')

%% Trabajamos con 30 descriptores de fourier
N=30;
tmp=z;
tmp(N+1:end-N)=0;
figure, ax=axes; plot(log(abs(tmp))), title(ax, 'Descriptores escogidos')

% Vamos a ver qué hemos perdido
ss2=ifft(tmp);
rows=round(real(ss2)+250);
cols=round(imag(ss2)+250);
aux2=zeros(500);
aux2(sub2ind(size(aux2),rows,cols))=1;
figure, ax=axes; imshow(aux2), title(ax, 'Imagen con 30 descriptores de Fourier')

%% Trabajamos con 15 descriptores de fourier
N=15;
tmp=z;
tmp(N+1:end-N)=0;
figure, ax=axes; plot(log(abs(tmp))), title(ax, 'Descriptores escogidos')

% Vamos a ver qué hemos perdido
ss2=ifft(tmp);
rows=round(real(ss2)+250);
cols=round(imag(ss2)+250);
aux2=zeros(500);
aux2(sub2ind(size(aux2),rows,cols))=1;
figure, ax=axes; imshow(aux2), title(ax, 'Imagen con 15 descriptores de Fourier')

%% Trabajamos con 4 descriptores de fourier
N=4;
tmp=z;
tmp(N+1:end-N)=0;
figure, ax=axes; plot(log(abs(tmp))), title(ax, 'Descriptores escogidos')

% Vamos a ver qué hemos perdido
ss2=ifft(tmp);
rows=round(real(ss2)+250);
cols=round(imag(ss2)+250);
aux2=zeros(500);
aux2(sub2ind(size(aux2),rows,cols))=1;
figure, ax=axes; imshow(aux2), title(ax, 'Imagen con 4 descriptores de Fourier')