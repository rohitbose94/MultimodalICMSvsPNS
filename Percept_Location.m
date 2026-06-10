%% Perceived Data Figure Generation
% Load the perceived sensation data from cleaned multimodal experiments.
% Produce preliminary figures.

close all; clear all; clc;

%% Load Data
% Load the Cleaned Compiled Data from All Sessions in a .csv File Format
filename = 'C:\Users\Rohit\Box\Graczyk Lab - Bose\Projects\ReHAB\Multimodal\MultimodalData2023_Compiled.csv';
plotInfo.saveDir = 'C:\Users\Rohit\Box\Graczyk Lab - Bose\Projects\ReHAB\Multimodal\Plots';
sessionDate = '';

dataFull = readtable(filename);
dataLocation = dataFull(string(dataFull.experimentName) == "Multimodal Location",:);
dataDetected = dataLocation(dataLocation.detected == 1,:);

%% Figure Settings
% Saving details
plotInfo.create = false;
plotInfo.save = false;

% Font size
plotInfo.fontSize = 15;

% Figure dimensions
plotInfo.x0=300;
plotInfo.y0=200;
plotInfo.width=750;
plotInfo.height=525;
plotInfo.dimensions = [plotInfo.x0, plotInfo.y0, plotInfo.width, plotInfo.height];

% Colors for stimulators
color.NoStim = [192 192 192]; % gray
color.Tactor = [246 133 17]; %'#F68511', orange
color.PNS = [222 61 130]; %'#DE3D82', pink
color.ICMS = [20 122 243]; %'#147AF3', blue
color.setStimulator = [color.Tactor; color.PNS; color.ICMS; color.NoStim]/255;
color.setCondition = [color.Tactor; color.Tactor; color.Tactor; color.PNS; color.PNS; color.PNS; color.ICMS; color.ICMS; color.ICMS; color.NoStim]/255;

ceruleanPalette = createCeruleanPalette();

% Saving the heatmap
color.heatmap = ceruleanPalette(round(length(ceruleanPalette)*5/100):round(length(ceruleanPalette)*7/8),:);

%% Condition Setup
conditionSet = [ ...
    "Tactor Low", ...
    "Tactor Medium", ...
    "Tactor High", ...
    "PNS Low", ...
    "PNS Medium", ...
    "PNS High", ...
    "ICMS Low", ...
    "ICMS Medium", ...
    "ICMS High", ...
    "None"];

modailityElecSet = [...
    "Median Contact 5",...
    "Ulnar Contact 4",...
    "Lateral Electrode 10",...
    "Medial Electrode 59",...
    "Palm Near Index",...
    "Little Finger Base",...
    "Ring Fingertip",...
    "Index Fingertip"];

modalitySet = [ ...
    "Tactor", ...
    "PNS", ...
    "ICMS", ...
    "None"];

magnitudeSet = [ ...
    "Low", ...
    "Medium", ...
    "High", ...
    "None"];

%% Setup Hand Masks
% Load Reference Image
referenceImageDir = 'C:\GIT\SensoryFeedbackAnalysis-main\SensoryFeedbackAnalysis-main\essentials\handDiagram';
refImageFilename = strcat(referenceImageDir, filesep, 'Multimodal Hand Details.png');
referenceImageRGB = imread(refImageFilename);
referenceImageGray = rgb2gray(referenceImageRGB);

% Load Hand Area Image
silImageFilename = strcat(referenceImageDir, filesep, 'Multimodal Hand Silhouette.png');
silImageRGB = imread(silImageFilename);
silImageGray = rgb2gray(silImageRGB);
silImageBool = silImageGray>0;
silTotalPixels = sum(sum(silImageBool));

% Load the hand masks
handMaskDir = 'C:\GIT\SensoryFeedbackAnalysis-main\SensoryFeedbackAnalysis-main\essentials\handDiagram\masks';
maskSearchString = [handMaskDir filesep '*.png'];
handMaskFiles = dir(maskSearchString);
if(isempty(handMaskFiles))
    error('Mask file set is empty. Check file directory and search string');
end

% Read in the hand masks from pngs and convert to bools
numMasks = size(handMaskFiles,1);
maskStruct = struct();
maskNames = "";
maskAreaPixels = zeros(numMasks,1);
for m = 1:size(handMaskFiles,1)
    maskFilename = [handMaskDir filesep handMaskFiles(m).name];
    maskName = handMaskFiles(m).name(1:end-4);
    maskGray = rgb2gray(imread(maskFilename));
    maskBool = double(maskGray)>0;
    maskStruct.(maskName) = maskBool;
    maskNames(m,1) = string(maskName);
    maskAreaPixels(m) = sum(sum(maskBool));
end
maskAreaPercent = maskAreaPixels/silTotalPixels;

%% Create Projected Field Figures by Date
for sessionNum = 1

    data = dataDetected(dataDetected.set == sessionNum,:);

    sessionStartTime = data.experimentStartTime{1,:};
    sessionDate = sessionStartTime(1:10);

    numConditions = 9;% could be 10 if including catch trials
    locationsSummary = zeros(numConditions,numMasks);
    locationsRatio = zeros(size(locationsSummary));

    % For each condition
    for condition = [1:9] %based on conditions in library variable - 3,6,9 indicates the higest intensity for each modality
        % Create a mini table with just that condition's data
        miniTable = data(data.condition == condition,:);

        % Identify the number of trials that condition was presented
        numTrialsCondition = size(miniTable,1);

        % Create a variable to represent all the reported perceived locations
        locations = horzcat(miniTable.perceivedLocation{:,1});

        % For each possible location
        for locIndex = 1:numMasks
            loc = maskNames(locIndex);
            % Find the number of times the specific location was repeated
            % across all trials
            locationsSummary(condition,locIndex) = sum(count(locations,loc));
        end
        % Determine the percentage of times that each location was reported
        locationsRatio(condition,:) = locationsSummary(condition,:)./numTrialsCondition;
    end

    % Collapse frequency of region reported by stimulation modality
    indexSetGroups = [1:3; 4:6; 7:9];
    locationsRatioModality = zeros(3,numMasks);
    for indexSet = 1:3
        locationsRatioModality(indexSet,:) = sum(locationsRatio(indexSetGroups(indexSet,:),:))/3;
    end

    % Compute mean location area as a percentage
    locationArea = locationsRatio*maskAreaPercent;

    % Perceived Location by Modality, Hand Images
    % numModalities = 3;
    % for modality = 1:numModalities
    %     colorRGB = color.setStimulator(modality,:);
    %     figure
    %     imshow(referenceImageRGB)
    %     hold on;
    %     maskIndices = find(locationsRatioModality(modality,:)>0);
    %     for i = 1:length(maskIndices)
    %         locIndex = maskIndices(i);
    %         freqReported = locationsRatioModality(modality,locIndex);
    %         maskName = maskNames(locIndex);
    %         maskBool = maskStruct.(maskName);
    %         maskColored(:,:,1) = maskBool*colorRGB(1);
    %         maskColored(:,:,2) = maskBool*colorRGB(2);
    %         maskColored(:,:,3) = maskBool*colorRGB(3);
    %         maskFreqReported = zeros(size(maskBool));
    %         maskFreqReported(maskBool) = freqReported;
    %         image(maskColored,'AlphaData',maskFreqReported.*0.1)
    %     end
    %     titleString = strcat("Perceived Location for ",modalitySet(modality)," Hand Image");
    %     if(plotInfo.save)
    %         saveFilenamepng = strcat(plotInfo.saveDir, filesep, titleString, sessionDate, '.png');
    %         saveas(gcf,saveFilenamepng);
    %     end
    % end

    % Perceived Location by Condition, Hand Images
    for condition = [1:9]
        colorRGB = color.setCondition(condition,:);
        figure
        imshow(referenceImageRGB)
        hold on;
        maskIndices = find(locationsRatio(condition,:)>0);
        for i = 1:length(maskIndices)
            locIndex = maskIndices(i);
            freqReported = locationsRatio(condition,locIndex);
            maskName = maskNames(locIndex);
            maskBool = maskStruct.(maskName);
            maskColored(:,:,1) = maskBool*colorRGB(1);
            maskColored(:,:,2) = maskBool*colorRGB(2);
            maskColored(:,:,3) = maskBool*colorRGB(3);
            maskFreqReported = zeros(size(maskBool));
            maskFreqReported(maskBool) = freqReported;
            image(maskColored,'AlphaData',maskFreqReported*0.9)
        end
        titleString = strcat("Perceived Location for ",conditionSet(condition)," Hand Image");
        if(plotInfo.save)
            saveFilenamepng = strcat(plotInfo.saveDir, filesep, titleString, sessionDate, '.png');
            saveas(gcf,saveFilenamepng);
        end
    end
    % close all;
end



%% Create Projected Field Figures Overlapped
clc
condition = 1;
data1 = dataDetected(dataDetected.modality == modalitySet(condition),:);

for sessionNum = 1:9

    data = dataDetected(dataDetected.set == sessionNum,:);

    sessionStartTime = data.experimentStartTime{1,:};
    sessionDate = sessionStartTime(1:10);

    numConditions = 9;% could be 10 if including catch trials
    locationsSummary = zeros(numConditions,numMasks);
    locationsRatio = zeros(size(locationsSummary));

    % For each condition
    for condition = 6 %:numConditions %based on conditions in library variable
        % Create a mini table with just that condition's data
        colorRGB = color.setStimulator(floor(condition/3)+1,:);
        miniTable = data(data.condition == condition,:);

        figure
            imshow(referenceImageRGB)
            hold on;
        % For each possible trial & location
        for trialIdx = 1:height(miniTable)-floor(height(miniTable)/2)
            
        
            for locIndex = 1:numMasks
                freqReported (locIndex) = count(miniTable.perceivedLocation{trialIdx},maskNames(locIndex));
            end
            maskIndices = find(freqReported>0);
            for i = 1:length(maskIndices)
                locIndex = maskIndices(i);
                % freqReported1 = locationsRatioModality(modality,locIndex);
                maskName = maskNames(locIndex);
                maskBool = maskStruct.(maskName);
                maskColored(:,:,1) = maskBool*colorRGB(1);
                maskColored(:,:,2) = maskBool*colorRGB(2);
                maskColored(:,:,3) = maskBool*colorRGB(3);
                maskFreqReported = zeros(size(maskBool));
                maskFreqReported(maskBool) = 0.1;
                image(maskColored,'AlphaData',maskFreqReported)
            end
        end
    end
    disp("Done");
end

%% Perceived Location Area combining all 3 intensity and Stats

data=dataDetected;


Area_PNS4=data.perceivedLocationArea(data.modality=="PNS" & data.location == "Median Contact 5")*100;
Area_PNS5=data.perceivedLocationArea(data.modality=="PNS" & data.location == "Ulnar Contact 4")*100;

Area_ICMS10=data.perceivedLocationArea(data.modality=="ICMS" & data.location == "Electrode 10")*100;
Area_ICMS123=data.perceivedLocationArea(data.modality=="ICMS" & data.location == "Electrode 123")*100;


Area_TactorPNI=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Palm near Index")*100;
Area_TactorLFB=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Pinky Finger Base")*100;
Area_TactorRF=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Ring Fingertip")*100;
Area_TactorIF=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Index Fingertip")*100;


% AreaNorm={Area_PNS3', Area_PNS6', Area_PNS9', Area_ICMS3', Area_ICMS6', Area_ICMS9', Area_Tactor3', Area_Tactor6', Area_Tactor9'};
% stdAreaNorm=[std(Area_PNS3'), std(Area_PNS6'), std(Area_PNS9'), std(Area_ICMS3'), std(Area_ICMS6'), std(Area_ICMS9'), std(Area_Tactor3'), std(Area_Tactor6'), std(Area_Tactor9')];
% meanAreaNorm=[mean(Area_PNS3'), mean(Area_PNS6'), mean(Area_PNS9'), mean(Area_ICMS3'), mean(Area_ICMS6'), mean(Area_ICMS9'), mean(Area_Tactor3'), mean(Area_Tactor6'), mean(Area_Tactor9')];

AreaNorm={Area_PNS4', Area_PNS5', Area_ICMS10', Area_ICMS123', Area_TactorPNI', Area_TactorLFB', Area_TactorRF', Area_TactorIF'};
stdAreaNorm=[std(Area_PNS4'), std(Area_PNS5'), std(Area_ICMS10'), std(Area_ICMS123'), std(Area_TactorPNI'), std(Area_TactorLFB'), std(Area_TactorRF'), std(Area_TactorIF')];
meanAreaNorm=[mean(Area_PNS4'), mean(Area_PNS5'), mean(Area_ICMS10'), mean(Area_ICMS123'), mean(Area_TactorPNI'), mean(Area_TactorLFB'), mean(Area_TactorRF'), mean(Area_TactorIF')];


figure;
Colorr = [color.setStimulator(2,:);color.setStimulator(2,:); color.setStimulator(3,:);color.setStimulator(3,:); color.setStimulator(1,:);color.setStimulator(1,:);color.setStimulator(1,:);color.setStimulator(1,:);];
for modalityIndex=1:8
    Swarm(modalityIndex,AreaNorm{modalityIndex},'DistributionStyle','box','Color',Colorr(modalityIndex,:));
end
ylabel("Percept Location Area (%)")

% figure;
% for modalityIndex=1:3
%     errorbar(1:3, meanAreaNorm((modalityIndex-1)*3+1:(modalityIndex-1)*3+3), ...
%         stdAreaNorm((modalityIndex-1)*3+1:(modalityIndex-1)*3+3), '-o', 'LineWidth', 1.5, 'MarkerSize', 8, 'MarkerFaceColor', color.setStimulator(ceil(modalityIndex),:));
%     hold on
% end

%Stats for mean and std for each stim modality combining contacts
meanPNSArea = mean([Area_PNS4; Area_PNS5]);
stdPNSArea = std([Area_PNS4; Area_PNS5]);

meanICMSArea = mean([Area_ICMS10; Area_ICMS123]);
stdICMSArea = std([Area_ICMS10; Area_ICMS123]);

meanTactorArea = mean([Area_TactorPNI; Area_TactorLFB; Area_TactorRF; Area_TactorIF]);
stdTactorArea = std([Area_TactorPNI; Area_TactorLFB; Area_TactorRF; Area_TactorIF]);



dataforanova = ([Area_PNS4; Area_PNS5; Area_ICMS10; Area_ICMS123; Area_TactorPNI; Area_TactorLFB; Area_TactorRF; Area_TactorIF]);
groupforanova = ([ones(length(Area_PNS4),1); 2*ones(length(Area_PNS5),1); 3*ones(length(Area_ICMS10),1); 4*ones(length(Area_ICMS123),1); 5*ones(length(Area_TactorPNI),1); 6*ones(length(Area_TactorLFB),1); 7*ones(length(Area_TactorRF),1); 8*ones(length(Area_TactorIF),1) ]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats, "CriticalValueType","dunn-sidak");

%% Perceived Location Area for each stim intensity 

data=dataDetected;
Area_PNS4_3=data.perceivedLocationArea(data.modality=="PNS" & data.location == "Median Contact 5" & data.magnitudeNormalized == 0.3)*100;
Area_PNS4_6=data.perceivedLocationArea(data.modality=="PNS" & data.location == "Median Contact 5" & data.magnitudeNormalized == 0.6)*100;
Area_PNS4_9=data.perceivedLocationArea(data.modality=="PNS" & data.location == "Median Contact 5" & data.magnitudeNormalized == 0.9)*100;

Area_PNS5_3=data.perceivedLocationArea(data.modality=="PNS" & data.location == "Ulnar Contact 4" & data.magnitudeNormalized == 0.3)*100;
Area_PNS5_6=data.perceivedLocationArea(data.modality=="PNS" & data.location == "Ulnar Contact 4" & data.magnitudeNormalized == 0.6)*100;
Area_PNS5_9=data.perceivedLocationArea(data.modality=="PNS" & data.location == "Ulnar Contact 4" & data.magnitudeNormalized == 0.9)*100;

Area_ICMS10_3=data.perceivedLocationArea(data.modality=="ICMS" & data.location == "Electrode 10" & data.magnitudeNormalized == 0.3)*100;
Area_ICMS10_6=data.perceivedLocationArea(data.modality=="ICMS" & data.location == "Electrode 10" & data.magnitudeNormalized == 0.6)*100;
Area_ICMS10_9=data.perceivedLocationArea(data.modality=="ICMS" & data.location == "Electrode 10" & data.magnitudeNormalized == 0.9)*100;

Area_ICMS123_3=data.perceivedLocationArea(data.modality=="ICMS" & data.location == "Electrode 123" & data.magnitudeNormalized == 0.3)*100;
Area_ICMS123_6=data.perceivedLocationArea(data.modality=="ICMS" & data.location == "Electrode 123" & data.magnitudeNormalized == 0.6)*100;
Area_ICMS123_9=data.perceivedLocationArea(data.modality=="ICMS" & data.location == "Electrode 123" & data.magnitudeNormalized == 0.9)*100;


Area_TactorPNI_3=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Palm near Index" & data.magnitudeNormalized == 0.3)*100;
Area_TactorPNI_6=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Palm near Index" & data.magnitudeNormalized == 0.6)*100;
Area_TactorPNI_9=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Palm near Index" & data.magnitudeNormalized == 0.9)*100;

Area_TactorLFB_3=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Pinky Finger Base" & data.magnitudeNormalized == 0.3)*100;
Area_TactorLFB_6=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Pinky Finger Base" & data.magnitudeNormalized == 0.6)*100;
Area_TactorLFB_9=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Pinky Finger Base" & data.magnitudeNormalized == 0.9)*100;

Area_TactorRF_3=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Ring Fingertip" & data.magnitudeNormalized == 0.3)*100;
Area_TactorRF_6=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Ring Fingertip" & data.magnitudeNormalized == 0.6)*100;
Area_TactorRF_9=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Ring Fingertip" & data.magnitudeNormalized == 0.9)*100;

Area_TactorIF_3=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Index Fingertip" & data.magnitudeNormalized == 0.3)*100;
Area_TactorIF_6=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Index Fingertip" & data.magnitudeNormalized == 0.6)*100;
Area_TactorIF_9=data.perceivedLocationArea(data.modality=="Tactor" & data.location == "Index Fingertip" & data.magnitudeNormalized == 0.9)*100;

% concPNS4 = [Area_PNS4_3' Area_PNS4_6' Area_PNS4_9'];
% concPNS4norm = normalize(concPNS4,'range');
% Area_PNS4_3 = concPNS4norm (1:length(Area_PNS4_3))';
% Area_PNS4_6 = concPNS4norm (length(Area_PNS4_3)+1:length(Area_PNS4_3)+length(Area_PNS4_6))';
% Area_PNS4_9 = concPNS4norm (length(Area_PNS4_3)+length(Area_PNS4_6)+1:length(Area_PNS4_3)+length(Area_PNS4_6)+length(Area_PNS4_9))';
% 
% concPNS5 = [Area_PNS5_3' Area_PNS5_6' Area_PNS5_9'];
% concPNS5norm = normalize(concPNS5,'range');
% Area_PNS5_3 = concPNS5norm (1:length(Area_PNS5_3))';
% Area_PNS5_6 = concPNS5norm (length(Area_PNS5_3)+1:length(Area_PNS5_3)+length(Area_PNS5_6))';
% Area_PNS5_9 = concPNS5norm (length(Area_PNS5_3)+length(Area_PNS5_6)+1:length(Area_PNS5_3)+length(Area_PNS5_6)+length(Area_PNS5_9))';
% 
% concICMS10 = [Area_ICMS10_3' Area_ICMS10_6' Area_ICMS10_9'];
% concICMS10norm = normalize(concICMS10,'range');
% Area_ICMS10_3 = concICMS10norm (1:length(Area_ICMS10_3))';
% Area_ICMS10_6 = concICMS10norm (length(Area_ICMS10_3)+1:length(Area_ICMS10_3)+length(Area_ICMS10_6))';
% Area_ICMS10_9 = concICMS10norm (length(Area_ICMS10_3)+length(Area_ICMS10_6)+1:length(Area_ICMS10_3)+length(Area_ICMS10_6)+length(Area_ICMS10_9))';
% 
% concICMS123 = [Area_ICMS123_3' Area_ICMS123_6' Area_ICMS123_9'];
% concICMS123norm = normalize(concICMS123,'range');
% Area_ICMS123_3 = concICMS123norm (1:length(Area_ICMS123_3))';
% Area_ICMS123_6 = concICMS123norm (length(Area_ICMS123_3)+1:length(Area_ICMS123_3)+length(Area_ICMS123_6))';
% Area_ICMS123_9 = concICMS123norm (length(Area_ICMS123_3)+length(Area_ICMS123_6)+1:length(Area_ICMS123_3)+length(Area_ICMS123_6)+length(Area_ICMS123_9))';
% 
% concTactorPNI = [Area_TactorPNI_3' Area_TactorPNI_6' Area_TactorPNI_9'];
% concTactorPNInorm = normalize(concTactorPNI,'range');
% Area_TactorPNI_3 = concTactorPNInorm (1:length(Area_TactorPNI_3))';
% Area_TactorPNI_6 = concTactorPNInorm (length(Area_TactorPNI_3)+1:length(Area_TactorPNI_3)+length(Area_TactorPNI_6))';
% Area_TactorPNI_9 = concTactorPNInorm (length(Area_TactorPNI_3)+length(Area_TactorPNI_6)+1:length(Area_TactorPNI_3)+length(Area_TactorPNI_6)+length(Area_TactorPNI_9))';
% 
% concTactorLFB = [Area_TactorLFB_3' Area_TactorLFB_6' Area_TactorLFB_9'];
% concTactorLFBnorm = normalize(concTactorLFB,'range');
% Area_TactorLFB_3 = concTactorLFBnorm (1:length(Area_TactorLFB_3))';
% Area_TactorLFB_6 = concTactorLFBnorm (length(Area_TactorLFB_3)+1:length(Area_TactorLFB_3)+length(Area_TactorLFB_6))';
% Area_TactorLFB_9 = concTactorLFBnorm (length(Area_TactorLFB_3)+length(Area_TactorLFB_6)+1:length(Area_TactorLFB_3)+length(Area_TactorLFB_6)+length(Area_TactorLFB_9))';
% 
% concTactorRF = [Area_TactorRF_3' Area_TactorRF_6' Area_TactorRF_9'];
% concTactorRFnorm = normalize(concTactorRF,'range');
% Area_TactorRF_3 = concTactorRFnorm (1:length(Area_TactorRF_3))';
% Area_TactorRF_6 = concTactorRFnorm (length(Area_TactorRF_3)+1:length(Area_TactorRF_3)+length(Area_TactorRF_6))';
% Area_TactorRF_9 = concTactorRFnorm (length(Area_TactorRF_3)+length(Area_TactorRF_6)+1:length(Area_TactorRF_3)+length(Area_TactorRF_6)+length(Area_TactorRF_9))';
% 
% concTactorIF = [Area_TactorIF_3' Area_TactorIF_6' Area_TactorIF_9'];
% concTactorIFnorm = normalize(concTactorIF,'range');
% Area_TactorIF_3 = concTactorIFnorm (1:length(Area_TactorIF_3))';
% Area_TactorIF_6 = concTactorIFnorm (length(Area_TactorIF_3)+1:length(Area_TactorIF_3)+length(Area_TactorIF_6))';
% Area_TactorIF_9 = concTactorIFnorm (length(Area_TactorIF_3)+length(Area_TactorIF_6)+1:length(Area_TactorIF_3)+length(Area_TactorIF_6)+length(Area_TactorIF_9))';
% 
% AreaNorm={Area_PNS4', Area_PNS5', Area_ICMS10', Area_ICMS123', Area_TactorPNI', Area_TactorLFB', Area_TactorRF', Area_TactorIF'};
% stdAreaNorm=[std(Area_PNS4'), std(Area_PNS5'), std(Area_ICMS10'), std(Area_ICMS123'), std(Area_TactorPNI'), std(Area_TactorLFB'), std(Area_TactorRF'), std(Area_TactorIF')];
% meanAreaNorm=[mean(Area_PNS4'), mean(Area_PNS5'), mean(Area_ICMS10'), mean(Area_ICMS123'), mean(Area_TactorPNI'), mean(Area_TactorLFB'), mean(Area_TactorRF'), mean(Area_TactorIF')];


% Data for PNS4 and PNS5
mean_PNS4 = [mean(Area_PNS4_3), mean(Area_PNS4_6), mean(Area_PNS4_9)];
error_PNS4 = [std(Area_PNS4_3), std(Area_PNS4_6), std(Area_PNS4_9)];

mean_PNS5 = [mean(Area_PNS5_3), mean(Area_PNS5_6), mean(Area_PNS5_9)];
error_PNS5 = [std(Area_PNS5_3), std(Area_PNS5_6), std(Area_PNS5_9)];

figure;
% Bar plot
data = [mean_PNS4; mean_PNS5]';
dataerror = [error_PNS4; error_PNS5]';
b = bar(data);
hold on;

% Add error bars
ngroups = size(data, 1);
nbars = size(data, 2);
groupwidth = min(0.8, nbars / (nbars + 1.5));

for i = 1:nbars
    % X locations for the bars
    x = (1:ngroups) - groupwidth/2 + (2*i-1) * groupwidth / (2*nbars);
    errorbar(x, data(:, i), dataerror(:,i), '.k');
end
hold off;
legend('PNS4', 'PNS5');
ylabel('Mean Values');
xlabel('Conditions (Low, Med, High)');

% Data for ICMS10 and ICMS123
mean_ICMS10 = [mean(Area_ICMS10_3), mean(Area_ICMS10_6), mean(Area_ICMS10_9)];
error_ICMS10 = [std(Area_ICMS10_3), std(Area_ICMS10_6), std(Area_ICMS10_9)];

mean_ICMS123 = [mean(Area_ICMS123_3), mean(Area_ICMS123_6), mean(Area_ICMS123_9)];
error_ICMS123 = [std(Area_ICMS123_3), std(Area_ICMS123_6), std(Area_ICMS123_9)];

figure;
% Bar plot
data = [mean_ICMS10; mean_ICMS123]';
dataerror = [error_ICMS10; error_ICMS123]';
b = bar(data);
hold on;

% Add error bars
for i = 1:nbars
    x = (1:ngroups) - groupwidth/2 + (2*i-1) * groupwidth / (2*nbars);
    errorbar(x, data(:, i), dataerror(:,i), '.k');
end
hold off;
legend('ICMS10', 'ICMS123');
ylabel('Mean Values');
xlabel('Conditions (3, 6, 9)');

% Data for Tactor data
mean_TactorPNI = [mean(Area_TactorPNI_3), mean(Area_TactorPNI_6), mean(Area_TactorPNI_9)];
error_TactorPNI = [std(Area_TactorPNI_3), std(Area_TactorPNI_6), std(Area_TactorPNI_9)];

mean_TactorLFB = [mean(Area_TactorLFB_3), mean(Area_TactorLFB_6), mean(Area_TactorLFB_9)];
error_TactorLFB = [std(Area_TactorLFB_3), std(Area_TactorLFB_6), std(Area_TactorLFB_9)];

mean_TactorRF = [mean(Area_TactorRF_3), mean(Area_TactorRF_6), mean(Area_TactorRF_9)];
error_TactorRF = [std(Area_TactorRF_3), std(Area_TactorRF_6), std(Area_TactorRF_9)];

mean_TactorIF = [mean(Area_TactorIF_3), mean(Area_TactorIF_6), mean(Area_TactorIF_9)];
error_TactorIF = [std(Area_TactorIF_3), std(Area_TactorIF_6), std(Area_TactorIF_9)];

figure;
% Bar plot
data = [mean_TactorPNI; mean_TactorLFB; mean_TactorRF; mean_TactorIF]';
dataerror = [error_TactorPNI; error_TactorLFB; error_TactorRF; error_TactorIF]';
b = bar(data);
hold on;
ngroups = size(data, 1);
nbars = size(data, 2);
groupwidth = min(0.8, nbars / (nbars + 1.5));
% Add error bars
for i = 1:nbars
    x = (1:ngroups) - groupwidth/2 + (2*i-1) * groupwidth / (2*nbars);
    errorbar(x, data(:, i), dataerror(:,i), '.k');
end
hold off;
legend('TactorPNI', 'TactorLFB', 'TactorRF', 'TactorIF');
ylabel('Mean Values');
xlabel('Conditions (3, 6, 9)');


% Stats

dataforanova = ([Area_PNS4_3; Area_PNS4_6; Area_PNS4_9]);
groupforanova = ([ones(length(Area_PNS4_3),1); 2*ones(length(Area_PNS4_6),1); 3*ones(length(Area_PNS4_9),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");

dataforanova = ([Area_PNS5_3; Area_PNS5_6; Area_PNS5_9]);
groupforanova = ([ones(length(Area_PNS5_3),1); 2*ones(length(Area_PNS5_6),1); 3*ones(length(Area_PNS5_9),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");

dataforanova = ([Area_ICMS10_3; Area_ICMS10_6; Area_ICMS10_9]);
groupforanova = ([ones(length(Area_ICMS10_3),1); 2*ones(length(Area_ICMS10_6),1); 3*ones(length(Area_ICMS10_9),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");

dataforanova = ([Area_ICMS123_3; Area_ICMS123_6; Area_ICMS123_9]);
groupforanova = ([ones(length(Area_ICMS123_3),1); 2*ones(length(Area_ICMS123_6),1); 3*ones(length(Area_ICMS123_9),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");

dataforanova = ([Area_TactorPNI_3; Area_TactorPNI_6; Area_TactorPNI_9]);
groupforanova = ([ones(length(Area_TactorPNI_3),1); 2*ones(length(Area_TactorPNI_6),1); 3*ones(length(Area_TactorPNI_9),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");

dataforanova = ([Area_TactorLFB_3; Area_TactorLFB_6; Area_TactorLFB_9]);
groupforanova = ([ones(length(Area_TactorLFB_3),1); 2*ones(length(Area_TactorLFB_6),1); 3*ones(length(Area_TactorLFB_9),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");

dataforanova = ([Area_TactorRF_3; Area_TactorRF_6; Area_TactorRF_9]);
groupforanova = ([ones(length(Area_TactorRF_3),1); 2*ones(length(Area_TactorRF_6),1); 3*ones(length(Area_TactorRF_9),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");

dataforanova = ([Area_TactorIF_3; Area_TactorIF_6; Area_TactorIF_9]);
groupforanova = ([ones(length(Area_TactorIF_3),1); 2*ones(length(Area_TactorIF_6),1); 3*ones(length(Area_TactorIF_9),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");