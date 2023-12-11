%% Cargamos imagenes
im_obj=imread('coke.jpg');
figure, ax=axes; imshow(im_obj), title(ax, 'Objeto')

im_esc=imread('anunci.jpg');
figure, ax=axes; imshow(im_esc), title(ax, 'Anuncio')

%SIFT solo funciona con histogramas de orientaciones
im_obj=rgb2gray(im_obj);
im_esc=rgb2gray(im_esc);

%% 1. Detección de keypoints
kp_obj=detectSIFTFeatures(im_obj);
kp_esc=detectSIFTFeatures(im_esc);

figure, ax=axes; imshow(im_obj), title(ax, '100 keypoints objeto')
hold on
plot(selectStrongest(kp_obj,100))

figure, ax=axes; imshow(im_esc), title(ax, '500 keypoints de la escena')
hold on
plot(selectStrongest(kp_esc,500))

%% 2. Descripción de keypoints
[feat_obj, kp_obj]=extractFeatures(im_obj, kp_obj);
[feat_esc, kp_esc]=extractFeatures(im_esc, kp_esc);

%% 3. Emparejar keypoints
pairs=matchFeatures(feat_obj, feat_esc, 'MatchThreshold', 10);
match_kp_obj=kp_obj(pairs(:,1),:);
match_kp_esc=kp_esc(pairs(:,2),:);

figure, ax=axes;
showMatchedFeatures(im_obj, im_esc, match_kp_obj, match_kp_esc, 'montage')
title(ax, 'Emparejamientos putativos')

%% 4. Matching de objetos
[T, inlierIdx] = estimateGeometricTransform2D(match_kp_obj, match_kp_esc, 'affine');
inlier_kp_obj=match_kp_obj(inlierIdx,:);
inlier_kp_esc=match_kp_esc(inlierIdx,:);
figure, ax=axes;
showMatchedFeatures(im_obj, im_esc, inlier_kp_obj, inlier_kp_esc, 'montage')
title(ax, 'Emparejamientos sin outliers')

%% Calculamos box del objeto
[miday, midax]=size(im_obj);
box_obj=[1,100;midax,100;midax,miday;1,miday;1,100];

figure, ax=axes; imshow(im_obj);
hold on
line(box_obj(:,1),box_obj(:,2),'color','y');
title('Bounding Box');

%% Sacamos la lata en el escenario
box_esc=transformPointsForward(T, box_obj);

figure, ax=axes; imshow(im_esc);
hold on
line(box_esc(:,1),box_esc(:,2),'color','y');
title('Bounding Box');
