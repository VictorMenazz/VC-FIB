%% MAIN PROGRAM: Predict logo of image
% Main program can be used to detect simple or complex images. The program
% will ask the user which type of image is. If it is a complex image, the
% user can chose if it wants the program to automatically detect where the
% logo is located.

disp("RECONOCIMIENTO DE LOGOS EN IMAGENES");
disp("Autores: Víctor Mena, Martí Alonso");
disp(" ");
disp("Entrenando los modelos, porfavor espere.")

models = trainModels(@createModelCubicSVM);

while (true)
    file = input("Indique el nombre/ruta de l'archivo:", "s");
    while ~exist(file, 'file')
        disp("Fichero inexistente.");
        file = input("Indique el nombre/ruta de l'archivo:", "s");
    end
    im = imread(file);
    
    simple_complex = input("Indique si se trata de una imagen simple (1) o una imagen con un background complejo (2):");
    while (simple_complex ~= 1 && simple_complex ~= 2)
        disp("Opción incorrecte.");
        simple_complex = input("Indique si se trata de una imagen simple (1) o una imagen con un background complejo (2):");
    end
    
    if simple_complex == 2
        auto_detect = input("Indique si quiere indicar la ubicación del logo (1) o quiere que el programa la detecte automáticamente (2):");
        while (auto_detect ~= 1 && auto_detect ~= 2)
            disp("Opción incorrecte.");
            auto_detect = input("Indique si quiere indicar la ubicación del logo (1) o quiere que el programa la detecte automáticamente (2):");
        end
    
        if (auto_detect == 1)
            f = figure;imshow(im);title("Seleccionar logo");
            patch = imcrop(im);
            close(f);
            resized = imresize(patch, [256, 256]);
            simpleProcessing(models, resized);
        else
            complexProcessing(models, im);
        end
    else
        simpleProcessing(models, im);
    end
end

function simpleProcessing(models, im)
    brands = ["Nada" "Apple" "Blackberry" "Cisco" "Daewoo" "HP" "IBM" "Intel" "Motorola"];

    feats = getFeatures(im);
    scores = [];
    results = [];
    for j = 1:length(models)
        % Use the model to predict result
        [res, score] = models{j}(feats);
        % Save results for each individual brand model
        results(j) = res;
        scores(j) = -score(1);
    end
  
    % If model of any logo detects logo, get result of most confident
    % individual model
    if scores(1) > -0.5
        [m, idx] = max(scores(2:end));
        detected = idx + 1;
    else
        detected = 1;
    end
  
    % Display predicted result
    disp("Resultado: " + brands(detected));
end

function complexProcessing(models, im)
    brands = ["Nada" "Apple" "Blackberry" "Cisco" "Daewoo" "HP" "IBM" "Intel" "Motorola"];

    feats = getFeatures(im);

    % Detect possible logos using ROIs
    rois = extractROIsMultiPass(im);
    
    scores = [];
    results = [];
    for i = 1:length(rois)
        roi = rois{i};
        feats = getFeatures(roi);

        for j = 1:length(models)   
            % Use the model to predict result                                                 
            [res, score] = models{j}(feats);
            % Save results for each individual brand model and sub image
            results(i, j) = res;
            scores(i, j) = -score(1);
        end
    end
    
    % Use only the results where model of any logo detects a logo
    valid_scores = scores(scores(:,1) > -0.5, 2:end);

    % If model of any logo detects logo in any of the sub images, get 
    % result of most confident individual model
    if max(scores(:,1) > -0.5) == 1
        % Only use one max function if valid_scores has only one row
        if size(valid_scores, 1) == 1
            [m, idx] = max(valid_scores);
        else
            [m, idx] = max(max(valid_scores));
        end
        detected = idx + 1;
    else
        detected = 1;
    end
  
    % Display predicted result
    disp("Resultado: " + brands(detected));
end

