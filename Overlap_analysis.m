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

color.NoStim = [192 192 192]; % gray
color.Tactor = [246 133 17]; %'#F68511', orange
color.PNS = [222 61 130]; %'#DE3D82', pink
color.ICMS = [20 122 243]; %'#147AF3', blue
color.setStimulator = [ color.PNS; color.ICMS; color.Tactor; color.NoStim]/255;
color.setCondition = [color.PNS; color.PNS; color.PNS; color.ICMS; color.ICMS; color.ICMS; color.Tactor; color.Tactor; color.Tactor; color.NoStim]/255;

plotInfo.fontSize = 15;

% Figure dimensions
plotInfo.x0=300;
plotInfo.y0=200;
plotInfo.width=750;
plotInfo.height=525;
plotInfo.dimensions = [plotInfo.x0, plotInfo.y0, plotInfo.width, plotInfo.height];
%%
countT=0;countP=0;countI=0;countNone=0;
data=dataFull;

for i=1:height(data)
    if data.modality{i}=="Tactor" && data.detected(i)==0
        countT=countT+1;
    end
    if data.modality{i}=="PNS" && data.detected(i)==0
        countP=countP+1;
    end
    if data.modality{i}=="ICMS" && data.detected(i)==0
        countI=countI+1;
    end
    if data.modality{i}=="None" && data.detected(i)==0
        countNone=countNone+1;
    end
end

%% Overlap Projected Field Area 
data=dataDetected;
Area_PNS5_PNStactor=data.perceivedLocationArea(data.overlap=="PNS-tactor overlap" & data.location=="Median Contact 5");
Area_PNS5_Separate=data.perceivedLocationArea(data.overlap=="Separate" & data.location=="Median Contact 5");

Area_PNS4_ICMStactor=data.perceivedLocationArea(data.overlap=="ICMS-tactor overlap" & data.location=="Ulnar Contact 4");
Area_PNS4_PNStactor=data.perceivedLocationArea(data.overlap=="PNS-tactor overlap" & data.location=="Ulnar Contact 4");
Area_PNS4_Separate=data.perceivedLocationArea(data.overlap=="Separate" & data.location=="Ulnar Contact 4");

[h,p] = ranksum(Area_PNS5_PNStactor,Area_PNS5_Separate);
[h,p] = ranksum(Area_PNS4_PNStactor,Area_PNS4_Separate);
% dataforanova = ([Area_PNS4_ICMStactor;Area_PNS4_PNStactor;Area_PNS4_Separate]);
% groupforanova = ([ones(length(Area_PNS4_ICMStactor),1); 2*ones(length(Area_PNS4_PNStactor),1); 3*ones(length(Area_PNS4_Separate),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
% c = multcompare(stats);

Area_ICMS10_ICMStactor=data.perceivedLocationArea(data.overlap=="ICMS-tactor overlap" & data.location=="Electrode 10");
Area_ICMS10_PNStactor=data.perceivedLocationArea(data.overlap=="PNS-tactor overlap" & data.location=="Electrode 10");
Area_ICMS10_Separate=data.perceivedLocationArea(data.overlap=="Separate" & data.location=="Electrode 10");

Area_ICMS123_ICMStactor=data.perceivedLocationArea(data.overlap=="ICMS-tactor overlap" & data.location=="Electrode 123");
Area_ICMS123_Separate=data.perceivedLocationArea(data.overlap=="Separate" & data.location=="Electrode 123");

[h,p] = ranksum(Area_ICMS10_ICMStactor,Area_ICMS10_Separate);
[h,p] = ranksum(Area_ICMS123_ICMStactor,Area_ICMS123_Separate);

% dataforanova = ([Area_ICMS10_ICMStactor;Area_ICMS10_PNStactor;Area_ICMS10_Separate]);
% groupforanova = ([ones(length(Area_ICMS10_ICMStactor),1); 2*ones(length(Area_ICMS10_PNStactor),1); 3*ones(length(Area_ICMS10_Separate),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
% c = multcompare(stats);

dataforplot={Area_PNS5_PNStactor, Area_PNS5_Separate, Area_PNS4_PNStactor, Area_PNS4_Separate};

figure;
for i=1:4
    Swarm(i,dataforplot{i}*100,'DistributionStyle','Box','Color',color.setCondition(2,:));
    hold on
end

dataforplot={Area_ICMS10_ICMStactor, Area_ICMS10_Separate, Area_ICMS123_ICMStactor, Area_ICMS123_Separate};
for i=1:4
    Swarm(i+4,dataforplot{i}*100,'DistributionStyle','Box','Color',color.setCondition(4,:));
    hold on
end


%% Overlap Naturalness 
data=dataDetected;
Area_PNS5_PNStactor=data.perceivedNaturalness(data.overlap=="PNS-tactor overlap" & data.location=="Median Contact 5");
Area_PNS5_Separate=data.perceivedNaturalness(data.overlap=="Separate" & data.location=="Median Contact 5");

Area_PNS4_ICMStactor=data.perceivedNaturalness(data.overlap=="ICMS-tactor overlap" & data.location=="Ulnar Contact 4");
Area_PNS4_PNStactor=data.perceivedNaturalness(data.overlap=="PNS-tactor overlap" & data.location=="Ulnar Contact 4");
Area_PNS4_Separate=data.perceivedNaturalness(data.overlap=="Separate" & data.location=="Ulnar Contact 4");

Area_ICMS10_ICMStactor=data.perceivedNaturalness(data.overlap=="ICMS-tactor overlap" & data.location=="Electrode 10");
Area_ICMS10_PNStactor=data.perceivedNaturalness(data.overlap=="PNS-tactor overlap" & data.location=="Electrode 10");
Area_ICMS10_Separate=data.perceivedNaturalness(data.overlap=="Separate" & data.location=="Electrode 10");

Area_ICMS123_ICMStactor=data.perceivedNaturalness(data.overlap=="ICMS-tactor overlap" & data.location=="Electrode 123");
Area_ICMS123_Separate=data.perceivedNaturalness(data.overlap=="Separate" & data.location=="Electrode 123");


[h,p] = ttest2(Area_PNS5_PNStactor,Area_PNS5_Separate);
[h,p] = ttest2(Area_PNS4_PNStactor,Area_PNS4_Separate);
% dataforanova = ([Area_PNS4_ICMStactor;Area_PNS4_PNStactor;Area_PNS4_Separate]);
% groupforanova = ([ones(length(Area_PNS4_ICMStactor),1); 2*ones(length(Area_PNS4_PNStactor),1); 3*ones(length(Area_PNS4_Separate),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
% c = multcompare(stats);

[h,p] = ttest2(Area_ICMS10_ICMStactor,Area_ICMS10_Separate);
[h,p] = ttest2(Area_ICMS123_ICMStactor,Area_ICMS123_Separate);
% dataforanova = ([Area_ICMS10_ICMStactor;Area_ICMS10_PNStactor;Area_ICMS10_Separate]);
% groupforanova = ([ones(length(Area_ICMS10_ICMStactor),1); 2*ones(length(Area_ICMS10_PNStactor),1); 3*ones(length(Area_ICMS10_Separate),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
% c = multcompare(stats);

dataforplot={Area_PNS5_PNStactor, Area_PNS5_Separate, Area_PNS4_PNStactor, Area_PNS4_Separate};

figure;
for i=1:4
    Swarm(i,dataforplot{i},'DistributionStyle','Box','Color',color.setCondition(2,:));
    hold on
end
figure;
dataforplot={Area_ICMS10_ICMStactor, Area_ICMS10_Separate, Area_ICMS123_ICMStactor, Area_ICMS123_Separate};
for i=1:4
    Swarm(i+5,dataforplot{i},'DistributionStyle','Box','Color',color.setCondition(4,:));
    hold on
end

%% Overlap Perceived Intensity 
data=dataDetected;
Area_PNS5_PNStactor=data.perceivedIntensityNormalized(data.overlap=="PNS-tactor overlap" & data.location=="Median Contact 5");
Area_PNS5_Separate=data.perceivedIntensityNormalized(data.overlap=="Separate" & data.location=="Median Contact 5");

Area_PNS4_ICMStactor=data.perceivedIntensityNormalized(data.overlap=="ICMS-tactor overlap" & data.location=="Ulnar Contact 4");
Area_PNS4_PNStactor=data.perceivedIntensityNormalized(data.overlap=="PNS-tactor overlap" & data.location=="Ulnar Contact 4");
Area_PNS4_Separate=data.perceivedIntensityNormalized(data.overlap=="Separate" & data.location=="Ulnar Contact 4");

Area_ICMS10_ICMStactor=data.perceivedIntensityNormalized(data.overlap=="ICMS-tactor overlap" & data.location=="Electrode 10");
Area_ICMS10_PNStactor=data.perceivedIntensityNormalized(data.overlap=="PNS-tactor overlap" & data.location=="Electrode 10");
Area_ICMS10_Separate=data.perceivedIntensityNormalized(data.overlap=="Separate" & data.location=="Electrode 10");

Area_ICMS123_ICMStactor=data.perceivedIntensityNormalized(data.overlap=="ICMS-tactor overlap" & data.location=="Electrode 123");
Area_ICMS123_Separate=data.perceivedIntensityNormalized(data.overlap=="Separate" & data.location=="Electrode 123");

dataforplot={Area_PNS5_PNStactor, Area_PNS5_Separate, Area_PNS4_PNStactor, Area_PNS4_Separate};

figure;
for i=1:4
    Swarm(i,dataforplot{i},'DistributionStyle','Box','Color',color.setCondition(2,:));
    hold on
end

[h,p] = ranksum(Area_PNS5_PNStactor,Area_PNS5_Separate);
[h,p] = ranksum(Area_PNS4_PNStactor,Area_PNS4_Separate);
figure;
dataforplot={Area_ICMS10_ICMStactor, Area_ICMS10_Separate, Area_ICMS123_ICMStactor, Area_ICMS123_Separate};
for i=1:4
    Swarm(i+5,dataforplot{i},'DistributionStyle','Box','Color',color.setCondition(4,:));
    hold on
end

[h,p] = ranksum(Area_ICMS10_ICMStactor,Area_ICMS10_Separate);
[h,p] = ranksum(Area_ICMS123_ICMStactor,Area_ICMS123_Separate);


%% Quality

filename = 'C:\Users\Rohit\Box\Graczyk Lab - Bose\Projects\Multimodal\MultimodalData2023_Compiled.csv';
plotInfo.saveDir = 'C:\Users\Rohit\Box\Graczyk Lab - Bose\Projects\Multimodal\Plots';
sessionDate = '';

dataFull = readtable(filename);
dataQuality = dataFull(string(dataFull.experimentName) == "Multimodal Quality",:);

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
data= dataQuality;
Quality_PNS5_PNStactor_all=data.perceivedQuality(data.overlap=="PNS-tactor overlap" & data.location=="Median Contact 5");
Quality_PNS5_Separate_all=data.perceivedQuality(data.overlap=="Separate" & data.location=="Median Contact 5");

Quality_PNS4_ICMStactor_all=data.perceivedQuality(data.overlap=="ICMS-tactor overlap" & data.location=="Ulnar Contact 4");
Quality_PNS4_PNStactor_all=data.perceivedQuality(data.overlap=="PNS-tactor overlap" & data.location=="Ulnar Contact 4");
Quality_PNS4_Separate_all=data.perceivedQuality(data.overlap=="Separate" & data.location=="Ulnar Contact 4");

Quality_ICMS10_ICMStactor_all=data.perceivedQuality(data.overlap=="ICMS-tactor overlap" & data.location=="Electrode 10");
Quality_ICMS10_PNStactor_all=data.perceivedQuality(data.overlap=="PNS-tactor overlap" & data.location=="Electrode 10");
Quality_ICMS10_Separate_all=data.perceivedQuality(data.overlap=="Separate" & data.location=="Electrode 10");

Quality_ICMS123_ICMStactor_all=data.perceivedQuality(data.overlap=="ICMS-tactor overlap" & data.location=="Electrode 123");
Quality_ICMS123_Separate_all=data.perceivedQuality(data.overlap=="Separate" & data.location=="Electrode 123");

for qualityIndex = 1:length(qualityWordBank)
        quality = qualityWordBank(qualityIndex);
        % Find the number of times the specific location was repeated
        % across all trials
        Quality_PNS5_PNStactor(1,qualityIndex) = sum(count(Quality_PNS5_PNStactor_all,quality));
        Quality_PNS5_Separate(1,qualityIndex) = sum(count(Quality_PNS5_Separate_all,quality));

        Quality_PNS4_ICMStactor(1,qualityIndex) = sum(count(Quality_PNS4_ICMStactor_all,quality));
        Quality_PNS4_PNStactor(1,qualityIndex) = sum(count(Quality_PNS4_PNStactor_all,quality));
        Quality_PNS4_Separate(1,qualityIndex) = sum(count(Quality_PNS4_Separate_all,quality));

        Quality_ICMS123_ICMStactor(1,qualityIndex) = sum(count(Quality_ICMS123_ICMStactor_all,quality));
        Quality_ICMS123_Separate(1,qualityIndex) = sum(count(Quality_ICMS123_Separate_all,quality));

        Quality_ICMS10_ICMStactor(1,qualityIndex) = sum(count(Quality_ICMS10_ICMStactor_all,quality));
        Quality_ICMS10_PNStactor(1,qualityIndex) = sum(count(Quality_ICMS10_PNStactor_all,quality));
        Quality_ICMS10_Separate(1,qualityIndex) = sum(count(Quality_ICMS10_Separate_all,quality));
end

Quality_PNS5_PNStactor = Quality_PNS5_PNStactor./length(Quality_PNS5_PNStactor_all);
Quality_PNS5_Separate = Quality_PNS5_Separate./length(Quality_PNS5_Separate_all);
Quality_PNS4_ICMStactor = Quality_PNS4_ICMStactor./length(Quality_PNS4_ICMStactor_all);
Quality_PNS4_PNStactor = Quality_PNS4_PNStactor./length(Quality_PNS4_PNStactor_all);
Quality_PNS4_Separate = Quality_PNS4_Separate./length(Quality_PNS4_Separate_all);

Quality_ICMS123_ICMStactor = Quality_ICMS123_ICMStactor./length(Quality_ICMS123_ICMStactor_all);
Quality_ICMS123_Separate = Quality_ICMS123_Separate./length(Quality_ICMS123_Separate_all);
Quality_ICMS10_ICMStactor = Quality_ICMS10_ICMStactor./length(Quality_ICMS10_ICMStactor_all);
Quality_ICMS10_PNStactor = Quality_ICMS10_PNStactor./length(Quality_ICMS10_PNStactor_all);
Quality_ICMS10_Separate = Quality_ICMS10_Separate./length(Quality_ICMS10_Separate_all);

ceruleanPalette = createCeruleanPalette();
color.heatmap = ceruleanPalette(round(length(ceruleanPalette)*5/100):round(length(ceruleanPalette)*7/8),:);
qualityPercentageCondition = [Quality_PNS5_PNStactor;Quality_PNS5_Separate];

figure;
heatmap(round(qualityPercentageCondition*100,2), 'Colormap', color.heatmap, 'ColorbarVisible', 'on');
ax = gca;
ax.XData = qualityWordBank;
ax.YData = ["PNS-Mechanical","No overlap"];
titleString = 'Quality Word Frequency';
title(titleString);
xlabel('Quality Descriptive Words');
ylabel('Stimulation Presented');
set(gca,'Fontsize',plotInfo.fontSize)
%set(gcf,'position',[x0,y0,width,height])
set(gcf,'position',[0,50,1600,300]);

qualityPercentageCondition = [Quality_PNS4_ICMStactor; Quality_PNS4_PNStactor;Quality_PNS4_Separate];

figure;
heatmap(round(qualityPercentageCondition*100,2), 'Colormap', color.heatmap, 'ColorbarVisible', 'on');
ax = gca;
ax.XData = qualityWordBank;
ax.YData = ["ICMS-Mechanical","PNS-Mechanical","No overlap"];
titleString = 'Quality Word Frequency';
title(titleString);
xlabel('Quality Descriptive Words');
ylabel('Stimulation Presented');
set(gca,'Fontsize',plotInfo.fontSize)
%set(gcf,'position',[x0,y0,width,height])
set(gcf,'position',[0,50,1600,400]);


qualityPercentageCondition = [Quality_ICMS10_ICMStactor; Quality_ICMS10_PNStactor;Quality_ICMS10_Separate];

figure;
heatmap(round(qualityPercentageCondition*100,2), 'Colormap', color.heatmap, 'ColorbarVisible', 'on');
ax = gca;
ax.XData = qualityWordBank;
ax.YData = ["ICMS-Mechanical","PNS-Mechanical","No overlap"];
titleString = 'Quality Word Frequency';
title(titleString);
xlabel('Quality Descriptive Words');
ylabel('Stimulation Presented');
set(gca,'Fontsize',plotInfo.fontSize)
%set(gcf,'position',[x0,y0,width,height])
set(gcf,'position',[0,50,1600,400]);

qualityPercentageCondition = [Quality_ICMS123_ICMStactor; Quality_ICMS123_Separate];

figure;
heatmap(round(qualityPercentageCondition*100,2), 'Colormap', color.heatmap, 'ColorbarVisible', 'on');
ax = gca;
ax.XData = qualityWordBank;
ax.YData = ["ICMS-Mechanical","No overlap"];
titleString = 'Quality Word Frequency';
title(titleString);
xlabel('Quality Descriptive Words');
ylabel('Stimulation Presented');
set(gca,'Fontsize',plotInfo.fontSize)
%set(gcf,'position',[x0,y0,width,height])
set(gcf,'position',[0,50,1600,300]);


%%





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
% ax.YData = conditionSet(1:numConditions-1);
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

