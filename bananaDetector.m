function bananaDetector()
    % Load lightweight YOLOv4-tiny detector trained on COCO
    detector = yolov4ObjectDetector("tiny-yolov4-coco");

    % Open webcam
    cam = webcam;

    % Try to set a higher resolution (check your camera's supported list with webcam(cam.Index).AvailableResolutions)
    try
        cam.Resolution = '1920x1080';  % You can change to '1920x1080' if supported
    catch
        warning('Resolution not supported, using default.');
    end

    figure;
    frameCount = 0;

    while ishandle(gcf)
        % Capture frame at webcam resolution
        frame = snapshot(cam);

        % Run detection every 2nd frame to balance speed vs accuracy
        frameCount = frameCount + 1;
        if mod(frameCount, 2) == 0
            [bboxes, scores, labels] = detect(detector, frame);

            % Filter ONLY bananas
            bananaIdx = labels == "banana";
            bboxes = bboxes(bananaIdx, :);
            scores = scores(bananaIdx);
            labels = labels(bananaIdx);

            % Annotate bananas
            if ~isempty(bboxes)
                frame = insertObjectAnnotation(frame, "rectangle", bboxes, ...
                    strcat("Banana: ", string(round(scores, 2))));
                fprintf("🍌 Banana detected (%.2f)\n", max(scores));
            end
        end

        % Show results (you can resize display for speed, detection still uses full res)
        imshow(imresize(frame, 0.5));

        % Quit when 'q' is pressed in the figure window
        k = get(gcf, 'CurrentCharacter');
        if ~isempty(k) && k == 'q'
            break;
        end
        pause(0.01);
    end

    clear cam;
    close all;
end
