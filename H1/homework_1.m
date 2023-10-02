%% Carga imágenes
im1=imread('Blispac1.tif');
im1_gray=rgb2gray(im1);
im2=imread('Blispac2.tif');
im2_gray=rgb2gray(im2);
figure, ax=axes; imshow(im1),title(ax, 'Blispac1')
figure, ax=axes; imshow(im2),title(ax, 'Blispac2')

%% 1. Obtenir la imatge diferència entre el patró i la imatge Blispac2, i comprovar si la falta d'aliniament entre les imatges pot portar problemes en el control de qualitat.
diff=imabsdiff(im1,im2);
figure, ax=axes;imshow(diff),title(ax, 'Imagen diferencia')

diff_gray=rgb2gray(diff);

% Aplica filtro mediana y binariza imagen para eliminar pequeños errores
diff_med=medfilt2(diff_gray,[30,30]);
diff_bin=imbinarize(diff_med,0.07);
figure, ax=axes; imshow(diff_bin),title(ax, 'Imagen binarizada');

% Detecta errores
[c,] = imfindcircles(diff_bin, [10 40]);

% Muestra errores detectados
showCenters(diff, c);
title(ax, "Errores encontrados");

if ~isempty(c)
    if size(c,1) > 9
        disp('Detecto más pastillas de las que debería. Alinea mejor la imagen!!');
    else
        disp('Se detectaron pastillas defectuosas.');
    end
else
    disp('Todo correcto!');
end

%% 2. Obtenir la matriu de tranformació afí (T) que permeti alinear les dues imatges. Els valors de la matriu T s'hauran d'obtenir resolent les equacions pertinents, a partir de les coordenades de les pastilles en les imatges (podeu obtenir les coordenades de forma manual).

% Obtiene el centro de todas las circunferencias de las imágenes
[centers1] = imfindcircles(im1_gray, [10 40]);
[centers2] = imfindcircles(im2_gray, [10 40]);

% Reordena centros para que cada centro coincida con su original
% (basado en distancia).
s = size(centers1,1);
min = -1;
js = 1:s;
centers2_ordenados = zeros(s, 2);
for i = 1:s
    min = 1000000;
    minj = 0;
    for j = 1:s
        x = centers1(i,1)-centers2(j,1);
        y = centers1(i,2)-centers2(j,2);
        dist = x*x + y*y;
        if dist <= min
           minj = j;
           min = dist;
        end
    end
    centers2_ordenados(i,1) = centers2(minj,1);
    centers2_ordenados(i,2) = centers2(minj,2);
end

% Muestra los centros detectados para comprobar que el proceso se esté haciendo adecuadamente
showCenters(im1, centers1);
showCenters(im2, centers2_ordenados);

% Calcula la matriz de transformación de translación
tform = fitgeotform2d(centers2_ordenados, centers1, 'affine');

%% 3. Transformar geomètricament una de les imatges per a que quedi alineada amb l'altra. (podeu usar la funció imwarp)
% Aplica la matriz de transformación a la imagen 2 para alinearla con la imagen 1
im2_alineada = imwarp(im2, tform, OutputView=imref2d(size(im1)));
figure, ax=axes; imshow(im2_alineada),title(ax, 'Imagen transformada');

%% 4. Obtenir la imatge diferència entre les dues imatges alineades i detectar la presència de pastilles de color diferent.
diff_alineada=imabsdiff(im1,im2_alineada);
figure, ax=axes; imshow(diff_alineada),title(ax, 'Imagen diferencia alineada');

diff_gray_alineada=rgb2gray(diff_alineada);

% Elimina de la imagen diferencia todos los pixels que en la imagen
% transformada eran exactamente igual a 0 (generados en la transformación
% por falta de datos).
diff_gray_alineada=diff_gray_alineada .* uint8(rgb2gray(im2_alineada) ~= 0);

% Aplica filtro mediana y binariza para eliminar pequeños errores
diff_med_alineada=medfilt2(diff_gray_alineada,[30, 30]);
diff_bin_alineada=imbinarize(diff_med_alineada,0.07);
figure, ax=axes; imshow(diff_bin_alineada),title(ax, 'Imagen binarizada');

% Detecta errores
[c,] = imfindcircles(diff_bin_alineada, [10 40]);

% Mostramos las pastillas defectuosas
showCenters(im2_alineada, c);
title(ax, "Errores encontrados");

if ~isempty(c)
    disp('Se detectaron pastillas defectuosas.');
else
    disp('Todo correcto!');
end

% Declaración de la función creada para visualizar los centros de las
% circunferencias
function showCenters(im, c)
    figure, ax=axes; imshow(im)
    hold on
    labels = "p" + (1:size(c,1));
    plot(c(:,1),c(:,2),'b*')
    text(ax, c(:,1),c(:,2), labels)
    hold off
end