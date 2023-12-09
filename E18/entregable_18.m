%% Cargamos imágenes
im1=imread('team1.jpg');
im2=imread('team2.jpg');
im5=imread('team5.jpg');
im11=imread('team11.jpg');
im12=imread('team12.jpg');
figure, ax=axes; imshow(im1), title(ax, 'Equipo a buscar')
figure, ax=axes; 
subplot(1,4,1), imshow(im2)
subplot(1,4,2), imshow(im5)
subplot(1,4,3), imshow(im11)
subplot(1,4,4), imshow(im12)

%% Extraemos imagen normalizada
im1=double(im1);
im=double(im1)./(im1(:,:,1)+im1(:,:,2)+im1(:,:,3)+1);
figure, ax=axes; imshow(im), title(ax, 'Imagen normalizada')

%% Sacamos histograma
Nbins=16;
h1=histo2D_double(im,Nbins);
figure, ax=axes; mesh(h1), title(ax, 'Histograma con orientaciones 16 bins')

h1=imgaussfilt(h1,1);
figure, ax=axes; mesh(h1), title(ax, 'Histograma con orientaciones 16 bins')

%% Creamos el resto de histograams
h2=histogram_full(im2, Nbins);
figure, ax=axes; mesh(h2), title(ax, 'Histograma Team2')

h5=histogram_full(im5, Nbins);
figure, ax=axes; mesh(h5), title(ax, 'Histograma Team5')

h11=histogram_full(im11, Nbins);
figure, ax=axes; mesh(h11), title(ax, 'Histograma Team11')

h12=histogram_full(im12, Nbins);
figure, ax=axes; mesh(h12), title(ax, 'Histograma Team12')

%% Comparamos histogramas
% Sumamos todas las cosas que tienen en común con im1 que es la imagen
% modelo
sim=zeros(4,1);
aux=min(h1,h2);
sim(1)=sum(aux(:));
aux=min(h1,h5);
sim(2)=sum(aux(:));
aux=min(h1,h11);
sim(3)=sum(aux(:));
aux=min(h1,h12);
sim(4)=sum(aux(:));

figure, ax=axes; bar(sim), title(ax, 'Resultado Malo')
%Resultado no tan bueno. No hay mucha discriminación de los resultados

%% Forma mejorada
% Trabajamos con cientos de patches aleatorios y así alguno coincidirá
% dentro de la camiseta y podremos obtener buenos resultados
im1=imread('team1.jpg');
im2=imread('team2.jpg');
im5=imread('team5.jpg');
im11=imread('team11.jpg');
im12=imread('team12.jpg');
figure, ax=axes; patch1=imcrop(im1);
figure, ax=axes; patch2=imcrop(im2);
figure, ax=axes; patch3=imcrop(im5);
figure, ax=axes; patch4=imcrop(im11);
figure, ax=axes; patch5=imcrop(im12);

h1=histogram_full(patch1, Nbins);
h2=histogram_full(patch2, Nbins);
h5=histogram_full(patch3, Nbins);
h11=histogram_full(patch4, Nbins);
h12=histogram_full(patch5, Nbins);

sim=zeros(4,1);
aux=min(h1,h2);
sim(1)=sum(aux(:));
aux=min(h1,h5);
sim(2)=sum(aux(:));
aux=min(h1,h11);
sim(3)=sum(aux(:));
aux=min(h1,h12);
sim(4)=sum(aux(:));

figure, ax=axes; bar(sim), title(ax, 'Resultado')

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
