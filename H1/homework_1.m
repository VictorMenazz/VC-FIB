%% Cargamos imágenes
im1=imread('Blispac1.tif');
im1_gris=rgb2gray(im1);
im2=imread('Blispac2.tif');
im2_gris=rgb2gray(im2);
figure,imshow(im1_gris),title('Blispac1')
figure,imshow(im2_gris),title('Blispac2')

%% 1. Obtenir la imatge diferència entre el patró i la imatge Blispac2, i comprovar si la falta d'aliniament entre les imatges pot portar problemes en el control de qualitat.
[rows, cols]= size(im1_gris);
im3=im1_gris;
for i = 1:rows
    for j = 1:cols
        if im1_gris(i,j) ~= im2_gris(i,j)
            im3(i,j)=im2_gris(i,j);
        end
    end
end
figure, ax=axes;imshow(im3),title(ax, 'Imatge diferència')

%% 2. Obtenir la matriu de tranformació afí (T) que permeti alinear les dues imatges. Els valors de la matriu T s'hauran d'obtenir resolent les equacions pertinents, a partir de les coordenades de les pastilles en les imatges (podeu obtenir les coordenades de forma manual).

%% 3. Transformar geomètricament una de les imatges per a que quedi alineada amb l'altra. (podeu usar la funció imwarp)

%% 4. Obtenir la imatge diferència entre les dues imatges alineades i detectar la presència de pastilles de color diferent.