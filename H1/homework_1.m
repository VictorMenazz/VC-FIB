%% Cargamos imágenes
im1=imread('Blispac1.tif');
im1_gris=rgb2gray(im1);
im2=imread('Blispac2.tif');
im2_gris=rgb2gray(im2);
figure,imshow(im1_gris),title('Blispac1')
figure,imshow(im2_gris),title('Blispac2')

%% 1. Obtenir la imatge diferència entre el patró i la imatge Blispac2, i comprovar si la falta d'aliniament entre les imatges pot portar problemes en el control de qualitat.
im3=im1-im2;
figure, ax=axes;imshow(im3),title(ax, 'Imatge diferència')

%% 2. Obtenir la matriu de tranformació afí (T) que permeti alinear les dues imatges. Els valors de la matriu T s'hauran d'obtenir resolent les equacions pertinents, a partir de les coordenades de les pastilles en les imatges (podeu obtenir les coordenades de forma manual).
%close all;

c1 = centers(im1_gris);
c2 = centers(im2_gris);

s = size(c1,1);
min = -1;
js = 1:s;
c2ord = zeros(s, 2);
for i = 1:s
    min = 1000000;
    minj = 0;
    for j = 1:s
        x = c1(i,1)-c2(j,1);
        y = c1(i,2)-c2(j,2);
        dist = x*x + y*y;
        if dist <= min
           minj = j;
           min = dist;
        end
    end
    c2ord(i,1) = c2(minj,1);
    c2ord(i,2) = c2(minj,2);
end

%showCenters(im1, c1);
%showCenters(im2, c2ord);

%[T] = estgeotform2d(c1,c2ord,"affine");
[T] = fitgeotform2d(c1,c2ord,"affine");

center = affineOutputView(size(im2),T1,"BoundsStyle","SameAsInput");
im4=imwarp(im1,T1,"OutputView",center);

%figure,imshow(im4),title('transformed');

im5=im2-im4;
figure,imshow(im5),title('subtraction');

function c = centers(im)
    bw = imbinarize(double(im)/255,0.5);
    s = regionprops(bw,'centroid');
    c = cat(1,s.Centroid);
end

function showCenters(im, c)
    figure,imshow(im);
    hold on
    labels = "p" + (1:size(c,1));
    plot(c(:,1),c(:,2),'b*')
    text(c(:,1),c(:,2), labels)
    hold off
end
%% 3. Transformar geomètricament una de les imatges per a que quedi alineada amb l'altra. (podeu usar la funció imwarp)

%% 4. Obtenir la imatge diferència entre les dues imatges alineades i detectar la presència de pastilles de color diferent.