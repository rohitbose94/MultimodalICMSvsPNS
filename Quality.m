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

%% Quality
data = readtable(filename);
numConditions=10;
% Quality Word Set
qualityWordBank = [ ...
"Touch", ...
"Pressure", ...
"Tingling", ...
"Gradual", ...
"Sudden", ...
"Squeezing", ...
"Buzzing", ...
"Vibrating", ...
"Electrical", ...
"Gentle", ...
"Startling", ...
"Movement (Joint)", ... 
"Stinging"];%, ...
%"Contracting", ...
%"Uncomfortable", ...
%"Painful", ...
%"Warm", ...
%"Cool", ...
%"Rough ", ...
%"Smooth", ...
%"Sharp", ...
%"Fuzzy" ... %, ...
%"None" ... %optional
%];

dataQuality = data(data.experimentName == "Multimodal Quality",:);
dataQuality = dataQuality(dataQuality.detected > 0,:);

% Extract Quality Word Frequency by Condition
% Initialize data summaries
qualitiesReported = zeros(numConditions-1,length(qualityWordBank));
qualityRatio = zeros(size(qualitiesReported));

% For each condition
for condition = 1:numConditions-1 %based on conditions in library variable
    % Create a mini table with just that condition's data
    miniTable = dataQuality(dataQuality.condition == condition,:);
    
    % Identify the number of trials that condition was presented
    numTrialsCondition = size(miniTable,1);
    
    % Create a variable to represent all the reported perceived locations
    qualities = horzcat(miniTable.perceivedQuality{:,1});
    
    % For each possible location
    for qualityIndex = 1:length(qualityWordBank)
        quality = qualityWordBank(qualityIndex);
        % Find the number of times the specific location was repeated
        % across all trials
        qualitiesReported(condition,qualityIndex) = sum(count(qualities,quality));
    end
    % Determine the percentage of times that each location was reported
    qualityRatio(condition,:) = qualitiesReported(condition,:)./numTrialsCondition;
end

qualityPercentageCondition = round(qualityRatio*100,2);

% Quality Words Heatmap by Condition
figure
heatmap((qualityPercentageCondition), 'Colormap', color.heatmap, 'ColorbarVisible', 'on')
ax = gca;
ax.XData = qualityWordBank;
ax.YData = conditionSet(1:numConditions-1);
titleString = 'Quality Word Frequency';
title(titleString);
xlabel('Quality Descriptive Words');
ylabel('Stimulation Presented');
set(gca,'Fontsize',plotInfo.fontSize)
%set(gcf,'position',[x0,y0,width,height])
set(gcf,'position',[0,50,1600,650]);
titleString = 'Quality Word Frequency Heatmap';
saveFigureBH(titleString,plotInfo.saveDir,sessionDate,plotInfo.save)

% Quality Words Heatmap by Modality
indexSetGroups = [1:3; 4:6; 7:9];
qualityPercentageModality = zeros(3,length(qualityWordBank));
for indexSet = 1:3
    qualityPercentageModality(indexSet,:) = sum(qualityPercentageCondition(indexSetGroups(indexSet,:),:))/3;
end
figure
heatmap((qualityPercentageModality), 'Colormap', color.heatmap, 'ColorbarVisible', 'on')
ax = gca;
ax.XData = qualityWordBank;
ax.YData = modalitySet(1:3);
ax.FontSize = plotInfo.fontSize;
set(gca,'Fontsize',plotInfo.fontSize)
titleString = 'Quality Word Frequency by Modality';
title(titleString);
xlabel('Quality Descriptive Words');
ylabel('Stimulation Modality');
%set(gcf,'position',[x0,y0,width,height])
set(gcf,'position',[0,100,1700,400]);
titleString = 'Quality Word Frequency Heatmap by Modality';
saveFigureBH(titleString,plotInfo.saveDir,sessionDate,plotInfo.save)


% Quality Words Heatmap by Stimulation Magnitude
indexSetGroups = [1:3:9; 2:3:9; 3:3:9];
qualityPercentageMagnitude = zeros(3,length(qualityWordBank));
for indexSet = 1:3
    qualityPercentageMagnitude(indexSet,:) = sum(qualityPercentageCondition(indexSetGroups(indexSet,:),:))/3;
end
figure
heatmap((qualityPercentageMagnitude), 'Colormap', color.heatmap, 'ColorbarVisible', 'on')
ax = gca;
ax.XData = qualityWordBank;
ax.YData = magnitudeSet(1:3);
titleString = 'Quality Word Frequency by Magnitude';
title(titleString);
xlabel('Quality Descriptive Words');
ylabel('Stimulation Magnitude');
set(gca,'Fontsize',plotInfo.fontSize)
%set(gcf,'position',[x0,y0,width,height])
set(gcf,'position',[0,100,1700,400]);
titleString = 'Quality Word Frequency Heatmap by Magnitude';
saveFigureBH(titleString,plotInfo.saveDir,sessionDate,plotInfo.save)

% Quality Words Heatmap by Modality
figure
heatmap((qualityPercentageCondition), 'Colormap', color.heatmap, 'ColorbarVisible', 'on')
ax = gca;
ax.XData = qualityWordBank;
ax.YData = conditionSet(1:numConditions-1);
titleString = 'Quality Word Frequency';
title(titleString);
xlabel('Quality Descriptive Words');
ylabel('Stimulation Presented');
set(gca,'Fontsize',plotInfo.fontSize)
%set(gcf,'position',[x0,y0,width,height])
set(gcf,'position',[0,50,1600,650]);
titleString = 'Quality Word Frequency Heatmap';
saveFigureBH(titleString,plotInfo.saveDir,sessionDate,plotInfo.save)



%% PCA per session and per condition
numConditions=10;
qualityWordBank = [ ...
"Touch", ...
"Pressure", ...
"Tingling", ...
"Gradual", ...
"Sudden", ...
"Squeezing", ...
"Buzzing", ...
"Vibrating", ...
"Electrical", ...
"Gentle", ...
"Startling", ...
"Movement (Joint)", ... 
"Stinging"];%, ...
%"Contracting", ...
%"Uncomfortable", ...
%"Painful", ...
%"Warm", ...
%"Cool", ...
%"Rough ", ...
%"Smooth", ...
%"Sharp", ...
%"Fuzzy" ... %, ...
%"None" ... %optional
%];

dataQuality = data(data.experimentName == "Multimodal Quality",:);
dataQuality = dataQuality(dataQuality.detected > 0,:);
qualitySet=[];
NaturalnessSet=[];
PerceivedIntensitySet=[];
StimIntensitySet=[];
ModalitySet=[];
qualityPCA=[];
for set=1:7
    
    for condition = 1:numConditions-1 %based on conditions in library variable
        % Create a mini table with just that condition's data
        miniTable = dataQuality((dataQuality.condition == condition & dataQuality.set == set),:);
    
        % Identify the number of trials that condition was presented
        numTrialsCondition = size(miniTable,1);
        
        % Create a variable to represent all the reported perceived locations
        qualities = horzcat(miniTable.perceivedQuality{:,1});
        
        % For each possible location
        for qualityIndex = 1:length(qualityWordBank)
            quality = qualityWordBank(qualityIndex);
            % Find the number of times the specific location was repeated
            % across all trials
            qualitiesReported(condition,qualityIndex) = sum(count(qualities,quality));
        end
        % Determine the percentage of times that each location was reported
        qualityRatio(condition,:) = qualitiesReported(condition,:)./numTrialsCondition;
        
        NaturalnessReported=mean(miniTable.perceivedNaturalnessNormalized);
        NaturalnessSet = vertcat(NaturalnessSet, NaturalnessReported);
        PerceivedIntensitySet = vertcat(PerceivedIntensitySet, mean(miniTable.perceivedIntensityNormalized));
        StimIntensitySet = vertcat(StimIntensitySet, mean(miniTable.magnitudeNormalized));
        ModalitySet = vertcat(ModalitySet, ceil(condition/3));

        
    end
    meas_offset = qualityRatio;
        [coeff,score,latent,tsquared,explained(set,:),mu] = pca(meas_offset);
        meas_projected = meas_offset * coeff(:,1:4);
    qualitySet = vertcat(qualitySet,qualityRatio);
    qualityPCA{set} = meas_projected;
    
end
%% PCA of quality data
% cond = 1:numConditions-1;
% meas = qualityRatio;
% meas_mean =  mean(meas,1); % Take the mean of each column/predictor
% % meas_offset = meas - meas_mean;
% meas_offset = meas; 
% % Perform PCA on the mean subtracted array
% [coeff,score,latent,tsquared,explained,mu] = pca(meas_offset);
% %inverse_coeffs = inv(coeffs); %doesn't work since coeffs isn't square
% 
% nd = 4; % Tweak this to change how many dimensions are used for the reconstruction, 
% % 4 dims explain 99% of the variance, 2 dims explain 95% of the variance
% meas_projected = meas_offset * coeff(:,1:nd);
% %meas_reconstructed = (meas_projected * inverse_coeffs(1:nd,:)) + meas_mean; % Reconstruct and add means back in
% meas_projected2 = meas_offset * coeff(:,1:nd)+meas_mean(1:nd);


%% Normalize by maximum intercondition distance which was set to 1
groupwithin=[];
grouptactorpns=[];
grouptactoricms=[];
grouppnsicms=[];
for set=1:7
    meas_projected = qualityPCA{set};
    distNorm.mat = squareform(pdist(meas_projected));

    for i = 1:numConditions-1
        distNorm.mat(i,i) = NaN;
        if i>1
            distNorm.mat(i,1:(i-1))= NaN;
        end
    end

    tactorSet = 1:3;
    pnsSet = 4:6;
    icmsSet = 7:9;
    
    
    distNorm.tactor = (distNorm.mat(tactorSet,tactorSet));
    distNorm.tactor = distNorm.tactor(~isnan(distNorm.tactor));
    distNorm.pns = (distNorm.mat(pnsSet,pnsSet));
    distNorm.pns = distNorm.pns(~isnan(distNorm.pns));
    distNorm.icms = (distNorm.mat(icmsSet,icmsSet));
    distNorm.icms = distNorm.icms(~isnan(distNorm.icms));
    distNorm.within = [distNorm.tactor;distNorm.pns;distNorm.icms];
    distNorm.tactorpns = (distNorm.mat(tactorSet,pnsSet));
    distNorm.tactorpns = distNorm.tactorpns(:); 
    distNorm.tactoricms = (distNorm.mat(tactorSet,icmsSet));
    distNorm.tactoricms = distNorm.tactoricms(:); 
    distNorm.pnsicms = (distNorm.mat(pnsSet,icmsSet));
    distNorm.pnsicms = distNorm.pnsicms(:); 
    groupwithin = [groupwithin; distNorm.within];
    grouptactorpns = [grouptactorpns; distNorm.tactorpns];
    grouptactoricms = [grouptactoricms; distNorm.tactoricms];
    grouppnsicms = [grouppnsicms; distNorm.pnsicms];
    
end
distNorm.compare = [grouptactorpns, grouptactoricms, grouppnsicms, groupwithin];
%%
figure
hold on
for i = 1:4
    Swarm(i,distNorm.compare(:,i),'DistributionStyle','Box');%,'Color',color.setStimulator(modalityIndex,:));
end

xlabel('Tactor-PNS | Tactor-ICMS | PNS-ICMS | Within');
ylabel('Quality Distance')
% set(gca,'Fontsize',plotInfo.fontSize)
titleString = 'Quality Distance Comparisons Normalized';
title(titleString);
% ylim([0,1.1])
saveFigureBH(titleString,plotInfo.saveDir,sessionDate,plotInfo.save)

% Statistics
% [p,anovaTab,stats] = anova1(distNorm.compare,1:4);
[p,tbl,stats] = kruskalwallis(distNorm.compare,1:4);
% pavlue is very significant, 0
c = multcompare(stats,"CriticalValueType","dunn-sidak");
% All groups are statistically separable from each other
disp("Quality Word Frequency Distance Normalized")
disp(strcat("Within-Modality: ",num2str(round(mean(distNorm.within),2))," +/- ",num2str(round(std(distNorm.within),2))))
disp(strcat("Tactor-PNS: ",num2str(round(mean(distNorm.tactorpns),2))," +/- ",num2str(round(std(distNorm.tactorpns),2))))
disp(strcat("Tactor-ICMS: ",num2str(round(mean(distNorm.tactoricms),2))," +/- ",num2str(round(std(distNorm.tactoricms),2))))
disp(strcat("PNS-ICMS: ",num2str(round(mean(distNorm.pnsicms),2))," +/- ",num2str(round(std(distNorm.pnsicms),2))))


