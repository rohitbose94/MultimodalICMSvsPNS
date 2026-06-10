%% Perceived Data Compiled Analysis
% Load the perceived sensation data from all cleaned multimodal experiments.
% Produce multisession figures. 
% Conduct multisession statistics.

close all; clear all; clc;

%% Load Data
% Load the Cleaned Compiled Data from All Sessions in a .csv File Format
filename = 'C:\Users\Rohit\Box\Graczyk Lab - Bose\Projects\ReHAB\Multimodal\MultimodalData2023_Compiled.csv';
plotInfo.saveDir = 'C:\Users\Rohit\Box\Graczyk Lab - Bose\Projects\ReHAB\Multimodal\Plots';
sessionDate = '';

data = readtable(filename);

%% Figure Settings
% Saving details
plotInfo.create = true;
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

locationSet = [ ...
"Median Contact 5", ...
"Ulnar Contact 4", ...
"Electrode 10", ...
"Electrode 123", ...
"Palm near Index", ...
"Pinky Finger Base", ...
"Ring Fingertip", ...
"Index Fingertip", ...
"None"];


conditionAxis = { ...
"Tactor Low", ...
"Tactor Medium", ...
"Tactor High", ...
"PNS Low", ...
"PNS Medium", ...
"PNS High", ...
"ICMS Low", ...
"ICMS Medium", ...
"ICMS High", ...
"None"};

modalitySet = [ ...
    "Tactor", ...
    "PNS", ...
    "ICMS", ...
    "None"];

modalityAxis = { ...
    "Tactor", ...
    "PNS", ...
    "ICMS", ...
    "None"};

magnitudeSet = [ ...
    "Low", ...
    "Medium", ...
    "High", ...
    "None"];

magnitudeAxis = { ...
    "Low", ...
    "Medium", ...
    "High", ...
    "None"};

numTrials.total = size(data,1);
numTrials.tactor = size(data(string(data.modality) == "Tactor",:),1);
numTrials.pns = size(data(string(data.modality) == "PNS",:),1);
numTrials.icms = size(data(string(data.modality) == "ICMS",:),1);
numTrials.nostim = size(data(string(data.modality) == "None",:),1);

%% Perceived Naturalness Figures

numConditions = 10;
numModalities = 4; 
detectedTrials = find(data.detected);
dataDetected = data(detectedTrials,:);
% Extract Naturalness Raw
naturalnessRaw = dataDetected.perceivedNaturalness;
% Extract Naturalness Normalized
naturalnessNorm = dataDetected.perceivedNaturalnessNormalized;
% Extract Modality
modalityString = dataDetected.perceivedModality;
conditionVec = dataDetected.condition;
modalityNum = ceil(dataDetected.condition/3);
% Extract Stimulation Magnitude
magnitudeNorm = (dataDetected.magnitudeNormalized*100);

% Perceived Naturalness vs Condition Raw
figure
xx=1;
for condition = [2,3,1]
    conditionTrials = find(dataDetected.modality == modalitySet(condition));
    Swarm(xx,naturalnessRaw(conditionTrials),'DistributionStyle','Box','Color',color.setCondition((condition-1)*3+1,:));
    xx=xx+1;
end
titleString = 'Naturalness Across Conditions';
title(titleString);
xlabel('Stimulation Condition');
ylabel('Perceived Naturalness');
set(gca,'Fontsize',plotInfo.fontSize)
if(plotInfo.save)
    saveFilenamejpg = [plotInfo.saveDir filesep char(titleString) sessionDate '.jpg'];
    saveas(gcf,saveFilenamejpg);
    saveFilename = [plotInfo.saveDir filesep char(titleString) sessionDate '.fig'];
    saveas(gcf,saveFilename);
end





conditionTrials1 = find(dataDetected.condition == 4);
conditionTrials2 = find(dataDetected.condition == 5);
conditionTrials3 = find(dataDetected.condition == 6);
dataforanova = ([naturalnessRaw(conditionTrials1); naturalnessRaw(conditionTrials2); naturalnessRaw(conditionTrials3)]);
groupforanova = ([ones(length(naturalnessRaw(conditionTrials1)),1); 2*ones(length(naturalnessRaw(conditionTrials2)),1); 3*ones(length(naturalnessRaw(conditionTrials3)),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");

conditionTrials1 = find(dataDetected.condition == 7);
conditionTrials2 = find(dataDetected.condition == 8);
conditionTrials3 = find(dataDetected.condition == 9);
dataforanova = ([naturalnessRaw(conditionTrials1); naturalnessRaw(conditionTrials2); naturalnessRaw(conditionTrials3)]);
groupforanova = ([ones(length(naturalnessRaw(conditionTrials1)),1); 2*ones(length(naturalnessRaw(conditionTrials2)),1); 3*ones(length(naturalnessRaw(conditionTrials3)),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");


conditionTrials1 = find(dataDetected.condition == 1);
conditionTrials2 = find(dataDetected.condition == 2);
conditionTrials3 = find(dataDetected.condition == 3);
dataforanova = ([naturalnessRaw(conditionTrials1); naturalnessRaw(conditionTrials2); naturalnessRaw(conditionTrials3)]);
groupforanova = ([ones(length(naturalnessRaw(conditionTrials1)),1); 2*ones(length(naturalnessRaw(conditionTrials2)),1); 3*ones(length(naturalnessRaw(conditionTrials3)),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");


% Bar plot

Nat_Tactor3 = naturalnessRaw([find(dataDetected.modality == "Tactor" & dataDetected.condition == 1)]);
Nat_Tactor6 = naturalnessRaw([find(dataDetected.modality == "Tactor" & dataDetected.condition == 2)]);
Nat_Tactor9 = naturalnessRaw([find(dataDetected.modality == "Tactor" & dataDetected.condition == 3)]);

Nat_PNS3 = naturalnessRaw([find(dataDetected.modality == "PNS" & dataDetected.condition == 4)]);
Nat_PNS6 = naturalnessRaw([find(dataDetected.modality == "PNS" & dataDetected.condition == 5)]);
Nat_PNS9 = naturalnessRaw([find(dataDetected.modality == "PNS" & dataDetected.condition == 6)]);

Nat_ICMS3 = naturalnessRaw([find(dataDetected.modality == "ICMS" & dataDetected.condition == 7)]);
Nat_ICMS6 = naturalnessRaw([find(dataDetected.modality == "ICMS" & dataDetected.condition == 8)]);
Nat_ICMS9 = naturalnessRaw([find(dataDetected.modality == "ICMS" & dataDetected.condition == 9)]);

data = [median(Nat_Tactor3); median(Nat_Tactor6); median(Nat_Tactor9)]';
dataerror = [std(Nat_Tactor3); std(Nat_Tactor6); std(Nat_Tactor9)]';
figure;
errorbar(data,dataerror,'Color',color.setStimulator(1,:));
xlim([0.8 3.2])

data = [mean(Nat_PNS3); mean(Nat_PNS6); mean(Nat_PNS9)]';
dataerror = [std(Nat_PNS3); std(Nat_PNS6); std(Nat_PNS9)]';
figure;
errorbar(data,dataerror,'Color',color.setStimulator(2,:));
xlim([0.8 3.2])

data = [mean(Nat_ICMS3); mean(Nat_ICMS6); mean(Nat_ICMS9)]';
dataerror = [std(Nat_ICMS3); std(Nat_ICMS6); std(Nat_ICMS9)]';
figure;
errorbar(data,dataerror,'Color',color.setStimulator(3,:));
xlim([0.8 3.2])



%One sample T-test Stats for comparing each modality naturalness to natural
%face touch
%PNS
clear naturalnessModality
modalityTrials = find(modalityNum == 2);
naturalnessModality(1:length(modalityTrials),1) = naturalnessRaw(modalityTrials);
[h,p] = signrank(naturalnessModality,10);
modalityTrials = find(modalityNum == 3);
naturalnessModality(1:length(modalityTrials),1) = naturalnessRaw(modalityTrials);
[h,p] = signrank(naturalnessModality,10);
modalityTrials = find(modalityNum == 1);
naturalnessModality(1:length(modalityTrials),1) = naturalnessRaw(modalityTrials);
[h,p] = signrank(naturalnessModality,10);


clear naturalnessModality
modalityTrialsPNS = find(modalityNum == 2);
modalityTrialsICMS = find(modalityNum == 3);
modalityTrialsTactor = find(modalityNum == 1);
dataforanova = ([naturalnessRaw(modalityTrialsPNS); naturalnessRaw(modalityTrialsICMS); naturalnessRaw(modalityTrialsTactor)]);
groupforanova = ([ones(length(naturalnessRaw(modalityTrialsPNS)),1); 2*ones(length(naturalnessRaw(modalityTrialsICMS)),1); 3*ones(length(naturalnessRaw(modalityTrialsTactor)),1)]);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");
