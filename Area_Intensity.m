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


%% 
data=dataFull;
Intenisty_PNS=data.perceivedIntensityNormalized(data.modality=="PNS");
Intenisty_ICMS=data.perceivedIntensityNormalized(data.modality=="ICMS");
Intenisty_Tactor=data.perceivedIntensityNormalized(data.modality=="Tactor");
Intenisty_None=data.perceivedIntensityNormalized(data.modality=="None");
IntensityNorm={Intenisty_PNS', Intenisty_ICMS', Intenisty_Tactor', Intenisty_None'};

% figure;
% for modalityIndex=1:4
%     Swarm(modalityIndex,IntensityNorm{modalityIndex},'DistributionStyle','box','Color',color.setStimulator(modalityIndex,:));
% end

dataforanova = ([Intenisty_PNS; Intenisty_ICMS; Intenisty_Tactor; Intenisty_None]);
groupforanova = ([ones(length(Intenisty_PNS),1); 2*ones(length(Intenisty_ICMS),1); 3*ones(length(Intenisty_Tactor),1); 4*ones(length(Intenisty_None),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova,'off');
% c = multcompare(stats);

% Simulated power analysis for Kruskal-Wallis
% Bootstrap power analysis for Kruskal-Wallis
numSimulations = 10000;
alpha = 0.05;
rejectedH0 = 0;

% Split the observed data by group (resample WITHIN each group to keep the effect)
groupIDs  = unique(groupforanova);
k         = numel(groupIDs);
groupData = cell(k,1);
for gi = 1:k
    groupData{gi} = dataforanova(groupforanova == groupIDs(gi));
end

N         = numel(dataforanova);
bootData  = zeros(N,1);
bootGroup = zeros(N,1);

for i = 1:numSimulations
    e = 0;
    for gi = 1:k
        x  = groupData{gi};
        ni = numel(x);
        bootData(e+1:e+ni)  = x(randi(ni, ni, 1));   % resample with replacement, same n
        bootGroup(e+1:e+ni) = groupIDs(gi);
        e = e + ni;
    end

    p_val = kruskalwallis(bootData, bootGroup, 'off');  % 'off' suppresses figures
    if p_val < alpha
        rejectedH0 = rejectedH0 + 1;
    end
end

powerEstimate = rejectedH0 / numSimulations;
disp(['Estimated Statistical Power: ', num2str(powerEstimate)]);

%% Perceived Intensity at different magnitude stim

data=dataDetected;
Intenisty_PNS3=data.perceivedIntensityNormalized(data.modality=="PNS" & data.magnitudeNormalized == 0.3);
Intenisty_PNS6=data.perceivedIntensityNormalized(data.modality=="PNS" & data.magnitudeNormalized == 0.6);
Intenisty_PNS9=data.perceivedIntensityNormalized(data.modality=="PNS" & data.magnitudeNormalized == 0.9);

Intenisty_ICMS3=data.perceivedIntensityNormalized(data.modality=="ICMS" & data.magnitudeNormalized == 0.3);
Intenisty_ICMS6=data.perceivedIntensityNormalized(data.modality=="ICMS" & data.magnitudeNormalized == 0.6);
Intenisty_ICMS9=data.perceivedIntensityNormalized(data.modality=="ICMS" & data.magnitudeNormalized == 0.9);

Intenisty_Tactor3=data.perceivedIntensityNormalized(data.modality=="Tactor" & data.magnitudeNormalized == 0.3);
Intenisty_Tactor6=data.perceivedIntensityNormalized(data.modality=="Tactor" & data.magnitudeNormalized == 0.6);
Intenisty_Tactor9=data.perceivedIntensityNormalized(data.modality=="Tactor" & data.magnitudeNormalized == 0.9);


IntensityNorm={Intenisty_PNS3', Intenisty_PNS6', Intenisty_PNS9', Intenisty_ICMS3', Intenisty_ICMS6', Intenisty_ICMS9', Intenisty_Tactor3', Intenisty_Tactor6', Intenisty_Tactor9'};
stdIntensityNorm=[std(Intenisty_PNS3'), std(Intenisty_PNS6'), std(Intenisty_PNS9'), std(Intenisty_ICMS3'), std(Intenisty_ICMS6'), std(Intenisty_ICMS9'), std(Intenisty_Tactor3'), std(Intenisty_Tactor6'), std(Intenisty_Tactor9')];
meanIntensityNorm=[mean(Intenisty_PNS3'), mean(Intenisty_PNS6'), mean(Intenisty_PNS9'), mean(Intenisty_ICMS3'), mean(Intenisty_ICMS6'), mean(Intenisty_ICMS9'), mean(Intenisty_Tactor3'), mean(Intenisty_Tactor6'), mean(Intenisty_Tactor9')];

figure;
count=1;
for modality=1:3
    for i=1:3
        bar(count,meanIntensityNorm(count),'FaceColor',color.setStimulator(ceil(modality),:));
        hold on;
        errorbar(count,meanIntensityNorm(count),stdIntensityNorm(count),'Color',[0 0 0]);
        count=count+1;
    end
end
figure;%modalityIndex,IntensityNorm{modalityIndex}
count=1;
for i=1:3
    for modality=1:3
        Swarm(count,IntensityNorm{count},'DistributionStyle','box','Color',color.setStimulator(ceil(modality),:));
        hold on;
        count=count+1;
    end
end
%Stats
dataforanova = ([Intenisty_PNS3; Intenisty_PNS6; Intenisty_PNS9;]);
groupforanova = ([ones(length(Intenisty_PNS3),1); 2*ones(length(Intenisty_PNS6),1); 3*ones(length(Intenisty_PNS9),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");


dataforanova = ([Intenisty_ICMS3; Intenisty_ICMS6; Intenisty_ICMS9;]);
groupforanova = ([ones(length(Intenisty_ICMS3),1); 2*ones(length(Intenisty_ICMS6),1); 3*ones(length(Intenisty_ICMS9),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");



dataforanova = ([Intenisty_Tactor3; Intenisty_Tactor6; Intenisty_Tactor9;]);
groupforanova = ([ones(length(Intenisty_Tactor3),1); 2*ones(length(Intenisty_Tactor6),1); 3*ones(length(Intenisty_Tactor9),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");


dataforanova = ([Intenisty_Tactor3; Intenisty_PNS3; Intenisty_ICMS3;]);
groupforanova = ([ones(length(Intenisty_Tactor3),1); 2*ones(length(Intenisty_PNS3),1); 3*ones(length(Intenisty_ICMS3),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");

dataforanova = ([Intenisty_Tactor6; Intenisty_PNS6; Intenisty_ICMS6;]);
groupforanova = ([ones(length(Intenisty_Tactor6),1); 2*ones(length(Intenisty_PNS6),1); 3*ones(length(Intenisty_ICMS6),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");

dataforanova = ([Intenisty_Tactor9; Intenisty_PNS9; Intenisty_ICMS9;]);
groupforanova = ([ones(length(Intenisty_Tactor9),1); 2*ones(length(Intenisty_PNS9),1); 3*ones(length(Intenisty_ICMS9),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");


%% Standard Deviation of Perceived Intensity

data=dataFull;
inten=([0.3 0.6 0.9]);
modalitySet={"PNS","ICMS","Tactor"};
for i=1:3
    for modality=1:3
        count=1;
        for day=1:14
            dd=data.perceivedIntensityNormalized(data.modality==modalitySet{modality} & data.magnitudeNormalized == inten(i) & data.day==day);
            intenstd{modality,i}(day)=std(dd);
        end
        
    end
end

figure;
count=1;
for modality=1:3
    % for i=1:3
        Swarm(count,[intenstd{modality,1} intenstd{modality,2} intenstd{modality,3}],'DistributionStyle','box','Color',color.setStimulator(ceil(modality),:));
        count=count+1;
    % end
end

figure;
count=1;
for modality=1:3
    for i=1:3
        bar(count,mean(intenstd{modality,i}),'FaceColor',color.setStimulator(ceil(modality),:));
        hold on;
        errorbar(count,mean(intenstd{modality,i}),std(intenstd{modality,i}),'Color',[0 0 0]);
        count=count+1;
    end
end

dataforanova = ([intenstd{1,1},intenstd{1,2},intenstd{1,3},intenstd{2,1},intenstd{2,2},intenstd{2,3},intenstd{3,1},intenstd{3,2},intenstd{3,3}]);
groupforanova = ([ones(length(intenstd{1,1}),1); ones(length(intenstd{1,2}),1); ones(length(intenstd{1,3}),1); 2*ones(length(intenstd{2,1}),1); 2*ones(length(intenstd{2,2}),1); 2*ones(length(intenstd{2,2}),1); 3*ones(length(intenstd{3,1}),1); 3*ones(length(intenstd{3,2}),1); 3*ones(length(intenstd{3,3}),1)]);
% [p,tbl,stats] = anova1(dataforanova, groupforanova);
[p,tbl,stats] = kruskalwallis(dataforanova, groupforanova);
c = multcompare(stats,"CriticalValueType","dunn-sidak");




%% Count of stims that was not felt

data=dataFull;
PNS_notfelt=data.perceivedIntensityNormalized(data.modality=="PNS" & data.detected == 0);
PNS_total=data.perceivedIntensityNormalized(data.modality=="PNS");


ICMS_notfelt=data.perceivedIntensityNormalized(data.modality=="ICMS" & data.detected == 0);
ICMS_total=data.perceivedIntensityNormalized(data.modality=="ICMS");

Tactor_notfelt=data.perceivedIntensityNormalized(data.modality=="Tactor" & data.detected == 0);
Tactor_total=data.perceivedIntensityNormalized(data.modality=="Tactor");

figure;
bar([(length(PNS_notfelt)/length(PNS_total))*100 (length(ICMS_notfelt)/length(ICMS_total))*100 (length(Tactor_notfelt)/length(Tactor_total))*100]);

