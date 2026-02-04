%%% Trauma film study
%============================================================================================
% Final analyses pipeline:

% Examining the effects of sleep in stress adaptation after a laboratory trauma
% Y. Azza, M. K. Kammerer, H.-V. Ngo, M. Ehsanifard, A. Wick, K. Junghans, I. Wilhelm-Groch



% Recommended folder structure:
% your_project_folder/
% ├── data/
% ├── results/
% │   └── plots/
% └── tfp_analyses1125.m

%% %% Spindle Analysis: Load Data and Preprocess

clear
ft_defaults

% timekeeping
statime = tic;

%% Define input/output paths (EDIT these before running)

% Folder with your EEG data and results
dirData = 'YOUR/PATH/TO/DATA';           % e.g., 'data/' or 'C:/project/data'

% Folder where results will be saved
dirSave = 'YOUR/PATH/TO/SAVE/RESULTS';   % e.g., 'results/'

% Path to electrode montage file
filMont = 'YOUR/PATH/TO/MONTAGE.mat';    % e.g., 'tfp_mont.mat'

% Optional: where to save final .mat file
filSave = fullfile(dirSave, 'tfp_spiChara.mat');

    ft_defaults
    
% Set output directory (adjust this if needed)
outputDir = fullfile('results', 'plots');
if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end



    filSave = 'tfp_spiChara';

    ft_defaults    
    
    %% prepare montage
    inMont  = load(filMont);
    inLabel = ft_channelselection({'all'; '-AFp1'; '-M*'; '-*EOG'; '-EMG'; '-EKG'; '-SCR'; '-*dir'},inMont.lay.label);
    %% fundamental parameters
numCond = 2;
numSub  = 22;
numCh   = 63;
fsample = 500;
    %% Subjects files
    % emotional vs neutral
    inSub       = cell(numSub,numCond);
    inSub(1,:)  = {'TFP001EN1', 'TFP001EN2_wiederholug'};
    inSub(2,:)  = {'TFP002EN2', 'TFP002EN1'};
    inSub(3,:)  = {'TFP004EN2', 'TFP004EN1'};
    inSub(4,:)  = {'TFP005EN1', 'TFP005EN2'};
    inSub(5,:)  = {'TFP008EN2', 'TFP008EN1'};
    inSub(6,:)  = {'TFP009EN2', 'TFP009EN1'};
    inSub(7,:)  = {'TFP011EN2', 'TFP011EN1'};
    inSub(8,:)  = {'TFP012EN2', 'TFP012EN1'};
    inSub(9,:)  = {'TFP013EN2', 'TFP013EN1'};
    inSub(10,:)  = {'TFP015EN1_schlaf', 'TFP015EN2'};
    inSub(11,:)  = {'TFP017EN2', 'TFP017EN1'};
    inSub(12,:)  = {'TFP019EN2_sleep', 'TFP019EN1'};
    inSub(13,:)  = {'TFP020EN1', 'TFP020EN2'};
    inSub(14,:)  = {'TFP021EN2', 'TFP021EN1'};
    inSub(15,:)  = {'TFP023EN1', 'TFP023EN2'};
    inSub(16,:)  = {'TFP024EN2', 'TFP024EN1'};
    inSub(17,:)  = {'TFP025EN1', 'TFP025EN2'};
    inSub(18,:)  = {'TFP027EN1_recovered', 'TFP027EN2'};
    inSub(19,:)  = {'TFP028EN1', 'TFP028EN2'};
    inSub(20,:)  = {'TFP030EN1', 'TFP030EN2'};
    inSub(21,:)  = {'TFP031EN2', 'TFP031EN1'};
    inSub(22,:)  = {'TFP032EN2', 'TFP032EN1'};
    %% results variables
    out = [];

    out.def.cond  = {'trauma';'neutral'};
    out.def.label   = ft_channelselection({'all'; '-AFp1'; '-M*'; '-*EOG'; '-EMG'; '-EKG'; '-SCR'; '-*dir'},inMont.lay.label);

    out.spiThres        = nan(numSub,numCond,numCh);
    out.spiCount        = nan(numSub,numCond,numCh);
    out.spiDensity      = nan(numSub,numCond,numCh);
    out.spiAmp          = nan(numSub,numCond,numCh);
    test= nan(numSub,numCond);
    %% Main loop
    fprintf('Analysing subject:');
    for iCond = 1 : numCond
    %     for iSub = ([1 : 11  13:23])
        for iSub = 1 : numSub
            fprintf(' %d', iSub);  

            %% load supplement
            inSupplmt = load(fullfile(dirData,[inSub{iSub,iCond} '_supplmt.mat']));

            spiEvts = inSupplmt.spiEvts;

            clear inSupplmt


            %% extract spindle properties
            out.spiThres(iSub,iCond,:)    = cell2mat({spiEvts.thres(:).main});
            out.spiCount(iSub,iCond,:)    = cell2mat({spiEvts.summary(:).numEvt});
            out.spiDensity(iSub,iCond,:)  = cell2mat({spiEvts.summary(:).numEvt}) ./ cell2mat({spiEvts.summary(:).tss});
            out.spiAmp(iSub,iCond,:)      = cell2mat({spiEvts.summary(:).envMean});
            test(iSub,iCond) = spiEvts.summary(1).tss;


        end     %% iSub
    end         %% iCond
    fprintf('\n');
    %% grand averages
    out.grdavg.spiThres     = squeeze(mean(out.spiThres,1));
    out.grdavg.spiCount     = squeeze(mean(out.spiCount,1));
    out.grdavg.spiDensity   = squeeze(mean(out.spiDensity,1));
    out.grdavg.spiAmp       = squeeze(mean(out.spiAmp,1));
    %% Save results
    fprintf('save results\n');

    save(fullfile(dirSave,[filSave '.mat']),'-struct','out');
    %% mean sem spindles
    % Initialize output structs for clarity
spindleStats = struct('count', [], 'density', [], 'amplitude', []);
metricNames = {'Count', 'Density', 'Amplitude'};
metrics = {'spiCount', 'spiDensity', 'spiAmp'};

for m = 1:length(metrics)
    metric = metrics{m};
    data = out.(metric);  % [subject x condition x channel]
    
    for iCond = 1:2  % 1 = trauma, 2 = neutral
        % Extract data for this condition across all subjects and channels
        tmp = squeeze(data(:, iCond, :));  % size: [22 x 63]
        
        % Average across channels for each subject
        subjMeans = mean(tmp, 2);  % size: [22 x 1]
        
        % Compute group-level mean and SEM
        groupMean = mean(subjMeans);
        groupSEM  = std(subjMeans) / sqrt(size(subjMeans, 1));
        
        % Store results
        spindleStats.(lower(metricNames{m})).mean(iCond) = groupMean;
        spindleStats.(lower(metricNames{m})).sem(iCond)  = groupSEM;
    end
    
    % Print results
    fprintf('\nSpindle %s:\n', metricNames{m});
    fprintf('Trauma:  Mean = %.4f, SEM = %.4f\n', spindleStats.(lower(metricNames{m})).mean(1), spindleStats.(lower(metricNames{m})).sem(1));
    fprintf('Neutral: Mean = %.4f, SEM = %.4f\n', spindleStats.(lower(metricNames{m})).mean(2), spindleStats.(lower(metricNames{m})).sem(2));
end
% Initialize
metrics = {'spiCount', 'spiDensity', 'spiAmp'};
metricNames = {'Spindle Count', 'Spindle Density', 'Spindle Amplitude'};

for m = 1:length(metrics)
    metric = metrics{m};
    
    % Extract spindle data: [subjects × channels]
    traumaData  = squeeze(out.(metric)(:,1,:));  % trauma
    neutralData = squeeze(out.(metric)(:,2,:));  % neutral

    % Average across channels
    traumaAvg  = mean(traumaData, 2);   % [22 x 1]
    neutralAvg = mean(neutralData, 2);  % [22 x 1]

    % Paired t-test
    [~, pval, ~, stats] = ttest(traumaAvg, neutralAvg);

    % Display result
    fprintf('\nPaired t-test for %s (trauma vs. neutral):\n', metricNames{m});
    fprintf('t(%d) = %.3f, p = %.4f\n', stats.df, stats.tstat, pval);
end

% --- Spindel-Daten pro Person und Bedingung (kanalübergreifender Mittelwert)
metrics = {'spiCount', 'spiDensity', 'spiAmp'};
metric_names = {'Spindle_Count', 'Spindle_Density', 'Spindle_Amplitude'};

% Initialisiere Struktur zum Speichern
spindle_data = struct();

for m = 1:length(metrics)
    metric = metrics{m};
    data = out.(metric);  % [subjects × condition × channels]
    
    % Mittelwert über Kanäle je Teilnehmer: ergibt [22 × 2]
    subj_mean = squeeze(mean(data, 3)); 
    
    % Speichern
    spindle_data.(metric_names{m}) = subj_mean;  % Spalten: [Trauma, Neutral]
end

% --- Speichern als .mat-Datei
save('spindle_data_for_plot.mat', 'spindle_data');

% --- Optional: Kontrolle in Excel
writematrix(spindle_data.Spindle_Count, 'spindle_count.csv');
writematrix(spindle_data.Spindle_Density, 'spindle_density.csv');
writematrix(spindle_data.Spindle_Amplitude, 'spindle_amplitude.csv');

    
%% Spindle Differences and Correlation Analyses

% fundamental parameters
numCond = 2;
numSub  = 22;
numCh   = 63;
fsample = 500;
    %% diff: spd density between E and N
            sfg                     = [];
            sfg.channel             = out.def.label;
            sfg.parameter           = 'avg';
            sfg.statistic           = 'depsamplesT';
            sfg.method              = 'montecarlo';
            sfg.tail                = 1;                    % zweiseitig
            sfg.alpha               = 0.05; 
            sfg.correctm            = 'cluster';
            sfg.numrandomization    = 100;
            sfg.neighbours          = inMont.neighbours;
            sfg.clusteralpha        = 0.05;
            sfg.clusterstatistic    = 'maxsum';
            sfg.correcttail         = 'alpha';
            sfg.minnbchan           = 1;

            sfg.design(1,1:2*numSub) = [ones(1,numSub) 2*ones(1,numSub)];
            sfg.design(2,1:2*numSub) = [1:numSub 1:numSub];

            sfg.ivar = 1; % independent variable
            sfg.uvar = 2; % subject numbers

            tmpData = cell(numCond,numSub);
            for iCond = 1 : numCond
                for iSub = 1 : numSub
                    tmpData{iCond,iSub}.time     = 0; 
                    tmpData{iCond,iSub}.label    = out.def.label;
                    tmpData{iCond,iSub}.dimord   = 'chan_time';
                    tmpData{iCond,iSub}.avg      = squeeze(out.spiDensity(iSub,iCond,:));
                                                   
                end
            end

            tmpStats = ft_timelockstatistics(sfg,tmpData{1,:},tmpData{2,:});

            out.tval = tmpStats.stat;
            out.pval = tmpStats.prob;
            out.mask = tmpStats.mask;

            clear tmpStats

            %out.grdavg 
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 9;

% Create a figure
figure;

% Define the dimensions for the topoplots and colorbars
topoplot_width = 0.29;  % Width of each topoplot
topoplot_height = 0.6;  % Height of each topoplot
colorbar_width = 0.02;  % Width of each colorbar
colorbar_height = 0.35; % Match colorbar height to topoplot height

% Define spacing
spacing = 0.0026; % Space between plots and colorbars
%total_spacing = 0.08; % Total spacing between plots (including colorbars)

% Coordinates for the topoplots and colorbars
left = 0.04; % Starting position from left

% Calculate vertical position for colorbars to center them
colorbar_vertical_center = 0.1 + topoplot_height / 2 - colorbar_height / 2;

% Plot condition 1
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = out.grdavg.spiDensity(1,:);
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title({'Spd Density:         ' 'Emotional (cond 1)'})

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot condition 2
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(out.grdavg.spiDensity(2,:));
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Neutral (cond 2)')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot difference
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(out.grdavg.spiDensity(1,:) - out.grdavg.spiDensity(2,:));
tfg.highlightchannel = out.def.label(out.mask);
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Difference')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Adjust figure size to ensure everything fits
figure_width = 3 * (topoplot_width + colorbar_width + spacing) + spacing;
figure_height = topoplot_height + 0.3; % Increase height to fit titles and labels

% Set figure size in pixels
set(gcf, 'Position', [100, 100, figure_width * 100, figure_height * 100]);

% Save the figure
% Increase figure size in inches (for larger output)
figure_width_inch = 16; % Set the width in inches
figure_height_inch = 7; % Set the height in inches

% Set figure size in inches
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);

    %% corr1: spd dens and intru
    
     % calc spd dens change (emotional c1 - neutral c2)
     out.C1minC2 = out.spiDensity(:,1,:)-out.spiDensity(:,2,:);
        %% load diary intrusion vals 
        d_int=readtable('intrusion_diary_sum_spd.csv');
        d_int = d_int(:,[2:end]);
        %convert to matrix
        emo_id = table2array(d_int);
        %% intrusion diary and spd dens change correlation accounting for multiple comparisons with cluster statistics:
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = emo_id'; % hier 22 werte der emo 1 rein
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
            for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));%korrekte Var?
                                  
            end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all
%            
        %% plot results
            tfg                 = [];
            tfg.layout          = inMont.lay;
            tfg.comment         = 'no';
            tfg.highlight       = 'on';
            tfg.highlightsymbol = '.';
            tfg.highlightcolor  = [1 1 0];
            tfg.highlightsize   = 30;  % Increase highlight size for better visibility

            % Create figure
            figure('Name',sprintf('%s power'));

            % Prepare data
            pltData         = [];
            pltData.label   = out.def.label;
            pltData.dimord  = 'chan_time';
            pltData.time    = 0;
            pltData.avg     = squeeze(out.rhoval);

            % Highlight selected channels
            tfg.highlightchannel = out.def.label(out.mask);

            % Plot the topoplot
            ft_topoplotER(tfg, pltData);

            % Set colormap and colorbar
            colormap(gca, hvn_cmap_coolwarm);
            cbar = colorbar;  % Create the colorbar and capture its handle

            % Set 5 ticks evenly spaced along the colorbar
            cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

            % Format tick labels to one decimal place
            cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

            % Increase the font size of the colorbar tick labels
            cbar.FontSize = 16;  % Adjust this value to your desired font size

            % Add title
            title('Correlation: spd density mean change (E-N) and intrusion diary');

            % Decrease figure size by 0.3 inches
            figure_width_inch = 10 - 3; % Decreased width in inches
            figure_height_inch = 8 - 3;  % Decreased height in inches

            % Set figure size
            set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);
    %% #corr2: spd dens and HR
    out.C1minC2 = out.spiDensity(:,1,:)-out.spiDensity(:,2,:);
        %% load hr min7-9 vals 
        hr=readtable('hr_mean_7-9_spd.csv');
        hr = hr(:,[2:end])
        %convert to matrix
        hr = table2array(hr)

        out.C1minC2
        %adapt spd file to hr file subjects
        out.C1minC2r = out.C1minC2([2:6,8,10:22],:)
        %% t correlation accounting for multiple comparisons with cluster statistics dens and hr change:
        %create dataset adapted to hr
        out.C1minC2a=out.C1minC2([2:6 8 10:22],:,:);
       
        numSub  = 19;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 1000; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = hr'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,19);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2a(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 30;  % Increase highlight size for better visibility

        % Create figure
        figure('Name',sprintf('%s power'));

        % Prepare data
        pltData         = [];
        pltData.label   = out.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(out.rhoval);

        % Highlight selected channels
        tfg.highlightchannel = out.def.label(out.mask);

        % Plot the topoplot
        ft_topoplotER(tfg, pltData);

        % Set colormap and colorbar
        colormap(gca, hvn_cmap_coolwarm);
        cbar = colorbar;  % Create the colorbar and capture its handle

        % Set 5 ticks evenly spaced along the colorbar
        cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

        % Format tick labels to one decimal place
        cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

        % Increase the font size of the colorbar tick labels
        cbar.FontSize = 16;  % Adjust this value to your desired font size

        % Add title
        title('Correlation: spd density mean change (E-N) and HR');

        % Decrease figure size by 0.3 inches
        figure_width_inch = 10 - 3; % Decreased width in inches
        figure_height_inch = 8 - 3;  % Decreased height in inches

        % Set figure size
        set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]); 
    %% corr3: spd dens and PANAS
    out.C1minC2 = out.spiDensity(:,1,:)-out.spiDensity(:,2,:);
        %% load PANAS
        panas=readtable('negPANAS_cng_emo.csv');
        panas = panas(:,[2:end])
        %convert to matrix
        panas = table2array(panas)      
        %% correlation accounting for multiple comparisons with cluster statistics dens and panas change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = panas'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        %% plot results 
                tfg                 = [];
                tfg.layout          = inMont.lay;
                tfg.comment         = 'no';
                tfg.highlight       = 'on';
                tfg.highlightsymbol = '.';
                tfg.highlightcolor  = [1 1 0];
                tfg.highlightsize   = 30;  % Increase highlight size for better visibility

                % Create figure
                figure('Name',sprintf('%s power'));

                % Prepare data
                pltData         = [];
                pltData.label   = out.def.label;
                pltData.dimord  = 'chan_time';
                pltData.time    = 0;
                pltData.avg     = squeeze(out.rhoval);

                % Highlight selected channels
                tfg.highlightchannel = out.def.label(out.mask);

                % Plot the topoplot
                ft_topoplotER(tfg, pltData);

                % Set colormap and colorbar
                colormap(gca, hvn_cmap_coolwarm);
                cbar = colorbar;  % Create the colorbar and capture its handle

                % Set 5 ticks evenly spaced along the colorbar
                cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

                % Format tick labels to one decimal place
                cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

                % Increase the font size of the colorbar tick labels
                cbar.FontSize = 16;  % Adjust this value to your desired font size

                % Add title
                title('Correlation: spd density mean change (E-N) and neg affect');

                % Decrease figure size by 0.3 inches
                figure_width_inch = 10 - 3; % Decreased width in inches
                figure_height_inch = 8 - 3;  % Decreased height in inches

                % Set figure size
                set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);               
    %% corr4: spd dens and SAM
    out.C1minC2 = out.spiDensity(:,1,:)-out.spiDensity(:,2,:);
        %% load SAM
        sam=readtable('change_sam.csv');
        sam = sam(:,[2:end])
        %convert to matrix
        sam = table2array(sam)       
        %% correlation accounting for multiple comparisons with cluster statistics dens and panas change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = sam'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 9;


        figure('Name',sprintf('%s power'));
        idx = 1;

       % for iTime = 1 %: numInt       
            %.. plot        
            pltData         = [];
            pltData.label   = out.def.label;
            pltData.dimord  = 'chan_time';
            pltData.time    = 0;
            pltData.avg     = squeeze(out.rhoval);

            tfg.highlightchannel    = out.def.label(out.mask);
            ft_topoplotER(tfg,pltData);

            colormap(gca,hvn_cmap_coolwarm);
            colorbar
            title('Correlation: spd dens mean change (E-N) and SAM')
%            
    %% diff: spd amplitude between E and N
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'depsamplesT';
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;                    % zweiseitig
        sfg.alpha               = 0.05; %0.05
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100;
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;

        sfg.design(1,1:2*numSub) = [ones(1,numSub) 2*ones(1,numSub)];
        sfg.design(2,1:2*numSub) = [1:numSub 1:numSub];

        sfg.ivar = 1; % independent variable
        sfg.uvar = 2; % subject numbers


        tmpData = cell(numCond,numSub);
        for iCond = 1 : numCond
            for iSub = 1 : numSub
                tmpData{iCond,iSub}.time     = 0; 
                tmpData{iCond,iSub}.label    = out.def.label;
                tmpData{iCond,iSub}.dimord   = 'chan_time';
                tmpData{iCond,iSub}.avg      = squeeze(out.spiAmp(iSub,iCond,:)) 
            end
        end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{1,:},tmpData{2,:});
    
        out.tval = tmpStats.stat;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        clear tmpStats 
        %% plot results

    tfg                 = [];
    tfg.layout          = inMont.lay;
    tfg.comment         = 'no';
    tfg.highlight       = 'on';
    tfg.highlightsymbol = '.';
    tfg.highlightcolor  = [1 1 0];
    tfg.highlightsize   = 9;

% Create a figure
figure;

% Define the dimensions for the topoplots and colorbars
topoplot_width = 0.29;  % Width of each topoplot
topoplot_height = 0.6;  % Height of each topoplot
colorbar_width = 0.02;  % Width of each colorbar
colorbar_height = 0.35; % Match colorbar height to topoplot height

% Define spacing
spacing = 0.0026; % Space between plots and colorbars
%total_spacing = 0.08; % Total spacing between plots (including colorbars)

% Coordinates for the topoplots and colorbars
left = 0.04; % Starting position from left

% Calculate vertical position for colorbars to center them
colorbar_vertical_center = 0.1 + topoplot_height / 2 - colorbar_height / 2;

% Plot condition 1
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = out.grdavg.spiAmp(1,:);
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title({'Spd Amplitude:         ' 'Emotional (cond 1)'})

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot condition 2
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(out.grdavg.spiAmp(2,:));
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Neutral (cond 2)')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot difference
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(out.grdavg.spiAmp(1,:) - out.grdavg.spiAmp(2,:));
tfg.highlightchannel = out.def.label(out.mask);
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Difference')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Adjust figure size to ensure everything fits
figure_width = 3 * (topoplot_width + colorbar_width + spacing) + spacing;
figure_height = topoplot_height + 0.3; % Increase height to fit titles and labels

% Set figure size in pixels
set(gcf, 'Position', [100, 100, figure_width * 100, figure_height * 100]);

% Save the figure
% Increase figure size in inches (for larger output)
figure_width_inch = 16; % Set the width in inches
figure_height_inch = 7; % Set the height in inches

% Set figure size in inches
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);

    %% corr1: spd amplitude and intrusion  
        % calc spd count change (emotional c1 - neutral c2)
        out.C1minC2 = out.spiAmp(:,1,:)-out.spiAmp(:,2,:);
        %% load diary intrusion vals 
        d_int=readtable('intrusion_diary_sum_spd.csv');
        d_int = d_int(:,[2:end]);
        %convert to matrix
        emo_id = table2array(d_int);
        %% intrusion diary and spd amp change correlation accounting for multiple comparisons with cluster statistics:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 0;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = emo_id'; 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
            for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));
            end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;       
      %% plot results 
            tfg                 = [];
            tfg.layout          = inMont.lay;
            tfg.comment         = 'no';
            tfg.highlight       = 'on';
            tfg.highlightsymbol = '.';
            tfg.highlightcolor  = [1 1 0];
            tfg.highlightsize   = 30;  % Increase highlight size for better visibility

            % Create figure
            figure('Name',sprintf('%s power'));

            % Prepare data
            pltData         = [];
            pltData.label   = out.def.label;
            pltData.dimord  = 'chan_time';
            pltData.time    = 0;
            pltData.avg     = squeeze(out.rhoval);

            % Highlight selected channels
            tfg.highlightchannel = out.def.label(out.mask);

            % Plot the topoplot
            ft_topoplotER(tfg, pltData);

            % Set colormap and colorbar
            colormap(gca, hvn_cmap_coolwarm);
            cbar = colorbar;  % Create the colorbar and capture its handle

            % Set 5 ticks evenly spaced along the colorbar
            cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

            % Format tick labels to one decimal place
            cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

            % Increase the font size of the colorbar tick labels
            cbar.FontSize = 16;  % Adjust this value to your desired font size

            % Add title
            title('Correlation: spd amp mean change (E-N) and intrusion diary');

            % Decrease figure size by 0.3 inches
            figure_width_inch = 10 - 3; % Decreased width in inches
            figure_height_inch = 8 - 3;  % Decreased height in inches

            % Set figure size
            set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);      
    %% corr2: *spd amp and HR
        out.C1minC2 = out.spiAmp(:,1,:)-out.spiAmp(:,2,:);
        %% load hr vals 
        hr=readtable('hr_mean_7-9_spd.csv');
        hr = hr(:,[2:end])
        %convert to matrix
        hr = table2array(hr)

        out.C1minC2
        %adapt spd file to hr file subjects
        out.C1minC2r = out.C1minC2([2:6,8,10:22],:)

% 
        %% *correlation accounting for multiple comparisons with cluster statistics dens and hr change:
        %create dataset adapted to hr
        out.C1minC2a=out.C1minC2([2:6 8 10:22],:,:);
       
        numSub  = 19;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 1000; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = hr'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,19);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2a(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;      
        %% plot results 
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 30;  % Increase highlight size for better visibility

% Create figure
figure('Name',sprintf('%s power'));

% Prepare data
pltData         = [];
pltData.label   = out.def.label;
pltData.dimord  = 'chan_time';
pltData.time    = 0;
pltData.avg     = squeeze(out.rhoval);

% Highlight selected channels
tfg.highlightchannel = out.def.label(out.mask);

% Plot the topoplot
ft_topoplotER(tfg, pltData);

% Set colormap and colorbar
colormap(gca, hvn_cmap_coolwarm);
cbar = colorbar;  % Create the colorbar and capture its handle

% Set 5 ticks evenly spaced along the colorbar
cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

% Format tick labels to one decimal place
cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

% Increase the font size of the colorbar tick labels
cbar.FontSize = 16;  % Adjust this value to your desired font size

% Add title
title('Correlation: spd amp mean change (E-N) and HR');

% Decrease figure size by 0.3 inches
figure_width_inch = 10 - 3; % Decreased width in inches
figure_height_inch = 8 - 3;  % Decreased height in inches

% Set figure size
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);
    %% #corr3: spd amp and PANAS
        out.C1minC2 = out.spiAmp(:,1,:)-out.spiAmp(:,2,:);
        %% load PANAS
        panas=readtable('negPANAS_cng_emo.csv');
        panas = panas(:,[2:end])
        %convert to matrix
        panas = table2array(panas)    
        %% correlation accounting for multiple comparisons with cluster statistics amp and panas change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = panas'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
         %% plot results 
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 30;  % Increase highlight size for better visibility

% Create figure
figure('Name',sprintf('%s power'));

% Prepare data
pltData         = [];
pltData.label   = out.def.label;
pltData.dimord  = 'chan_time';
pltData.time    = 0;
pltData.avg     = squeeze(out.rhoval);

% Highlight selected channels
tfg.highlightchannel = out.def.label(out.mask);

% Plot the topoplot
ft_topoplotER(tfg, pltData);

% Set colormap and colorbar
colormap(gca, hvn_cmap_coolwarm);
cbar = colorbar;  % Create the colorbar and capture its handle

% Set 5 ticks evenly spaced along the colorbar
cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

% Format tick labels to one decimal place
cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

% Increase the font size of the colorbar tick labels
cbar.FontSize = 16;  % Adjust this value to your desired font size

% Add title
title('Correlation: spd amp mean change (E-N) and negative affect');

% Decrease figure size by 0.3 inches
figure_width_inch = 10 - 3; % Decreased width in inches
figure_height_inch = 8 - 3;  % Decreased height in inches

% Set figure size
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);
    %% #corr4: spd amp and sam
        out.C1minC2 = out.spiAmp(:,1,:)-out.spiAmp(:,2,:);
        %% load sam
        sam=readtable('change_sam.csv');
        sam = sam(:,[2:end])
        %convert to matrix
        sam = table2array(sam)
        %% correlation accounting for multiple comparisons with cluster statistics amp and sam change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; 
        sfg.design = sam'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 9;


        figure('Name',sprintf('%s power'));
        idx = 1;

            %.. plot        
            pltData         = [];
            pltData.label   = out.def.label;
            pltData.dimord  = 'chan_time';
            pltData.time    = 0;
            pltData.avg     = squeeze(out.rhoval);

            tfg.highlightchannel    = out.def.label(out.mask);
            ft_topoplotER(tfg,pltData);

            colormap(gca,hvn_cmap_coolwarm);
            colorbar
            title('Correlation: spd amp mean change (E-N) and sam')
            print(['/Volumes/study_drive/tfp_final_analyses/plots/1_corr_spd_amp_MeanChange_sam.png'] , '-dpng', '-r600');
    %% diff: spd count between E and N
        %inPwr = out.spiCount;
        numSub  = 22;

        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'depsamplesT';
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;                    % zweiseitig
        sfg.alpha               = 0.05; %0.05
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100;
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;

        sfg.design(1,1:2*numSub) = [ones(1,numSub) 2*ones(1,numSub)];
        sfg.design(2,1:2*numSub) = [1:numSub 1:numSub];

        sfg.ivar = 1; % independent variable
        sfg.uvar = 2; % subject numbers


        tmpData = cell(numCond,numSub);
        for iCond = 1 : numCond
            for iSub = 1 : numSub
                tmpData{iCond,iSub}.time     = 0; 
                tmpData{iCond,iSub}.label    = out.def.label;
                tmpData{iCond,iSub}.dimord   = 'chan_time';
                tmpData{iCond,iSub}.avg      = squeeze(out.spiCount(iSub,iCond,:)) 
                                               
                                             
                                               
            end
        end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{1,:},tmpData{2,:});
    
        out.tval = tmpStats.stat;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        clear tmpStats
         
    out.grdavg 
        %% plot results 
% Create a figure
figure;

% Define the dimensions for the topoplots and colorbars
topoplot_width = 0.29;  % Width of each topoplot
topoplot_height = 0.6;  % Height of each topoplot
colorbar_width = 0.02;  % Width of each colorbar
colorbar_height = 0.35; % Match colorbar height to topoplot height

% Define spacing
spacing = 0.0026; % Space between plots and colorbars
%total_spacing = 0.08; % Total spacing between plots (including colorbars)

% Coordinates for the topoplots and colorbars
left = 0.04; % Starting position from left

% Calculate vertical position for colorbars to center them
colorbar_vertical_center = 0.1 + topoplot_height / 2 - colorbar_height / 2;

% Plot condition 1
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(out.grdavg.spiCount(1,:));
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title({'Spd Count:         ' 'Emotional (cond 1)'})

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot condition 2
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(out.grdavg.spiCount(2,:));
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Neutral (cond 2)')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot difference
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(out.grdavg.spiCount(1,:)-out.grdavg.spiCount(2,:));
tfg.highlightchannel = out.def.label(out.mask);
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Difference')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Adjust figure size to ensure everything fits
figure_width = 3 * (topoplot_width + colorbar_width + spacing) + spacing;
figure_height = topoplot_height + 0.3; % Increase height to fit titles and labels

% Set figure size in pixels
set(gcf, 'Position', [100, 100, figure_width * 100, figure_height * 100]);

% Save the figure
% Increase figure size in inches (for larger output)
figure_width_inch = 16; % Set the width in inches
figure_height_inch = 7; % Set the height in inches

% Set figure size in inches
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);

    %% corr1: *spd count and intru      
    % calc spd count change (emotional c1 - neutral c2)
    out.C1minC2 = out.spiCount(:,1,:)-out.spiCount(:,2,:);
        %% load diary intrusion vals 
        d_int=readtable('intrusion_diary_sum_spd.csv');
        d_int = d_int(:,[2:end]);
        %convert to matrix
        emo_id = table2array(d_int);
        %% *intrusion diary and spd count change correlation accounting for multiple comparisons with cluster statistics:
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = -1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = emo_id'; % hier 22 werte der emo 1 rein
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
            for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));
            end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;

d
        %% plot results 
            tfg                 = [];
            tfg.layout          = inMont.lay;
            tfg.comment         = 'no';
            tfg.highlight       = 'on';
            tfg.highlightsymbol = '.';
            tfg.highlightcolor  = [1 1 0];
            tfg.highlightsize   = 30;  % Increase highlight size for better visibility

            % Create figure
            figure('Name',sprintf('%s power'));

            % Prepare data
            pltData         = [];
            pltData.label   = out.def.label;
            pltData.dimord  = 'chan_time';
            pltData.time    = 0;
            pltData.avg     = squeeze(out.rhoval);

            % Highlight selected channels
            tfg.highlightchannel = out.def.label(out.mask);

            % Plot the topoplot
            ft_topoplotER(tfg, pltData);

            % Set colormap and colorbar
            colormap(gca, hvn_cmap_coolwarm);
            cbar = colorbar;  % Create the colorbar and capture its handle

            % Set 5 ticks evenly spaced along the colorbar
            cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

            % Format tick labels to one decimal place
            cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

            % Increase the font size of the colorbar tick labels
            cbar.FontSize = 16;  % Adjust this value to your desired font size

            % Add title
            title('Correlation: spd count mean change (E-N) and intrusion diary');

            % Decrease figure size by 0.3 inches
            figure_width_inch = 10 - 3; % Decreased width in inches
            figure_height_inch = 8 - 3;  % Decreased height in inches

            % Set figure size
            set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);           
    %% corr2: spd count and HR
        out.C1minC2 = out.spiCount(:,1,:)-out.spiCount(:,2,:);
        %% load hr vals 
        hr=readtable('hr_mean_7-9_spd.csv');
        hr = hr(:,[2:end])
        %convert to matrix
        hr = table2array(hr)

        out.C1minC2
        %adapt spd file to hr file subjects
        out.C1minC2r = out.C1minC2([2:6,8,10:22],:)                
        %% correlation accounting for multiple comparisons with cluster statistics dens and hr change:
        %create dataset adapted to hr
        out.C1minC2a=out.C1minC2([2:6 8 10:22],:,:);
       
        numSub  = 19;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 0;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 1000; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = hr'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,19);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2a(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;           
         %% plot results
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 30;  % Increase highlight size for better visibility

% Create figure
figure('Name',sprintf('%s power'));

% Prepare data
pltData         = [];
pltData.label   = out.def.label;
pltData.dimord  = 'chan_time';
pltData.time    = 0;
pltData.avg     = squeeze(out.rhoval);

% Highlight selected channels
tfg.highlightchannel = out.def.label(out.mask);

% Plot the topoplot
ft_topoplotER(tfg, pltData);

% Set colormap and colorbar
colormap(gca, hvn_cmap_coolwarm);
cbar = colorbar;  % Create the colorbar and capture its handle

% Set 5 ticks evenly spaced along the colorbar
cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

% Format tick labels to one decimal place
cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

% Increase the font size of the colorbar tick labels
cbar.FontSize = 16;  % Adjust this value to your desired font size

% Add title
title('Correlation: spd count mean change (E-N) and HR');

% Decrease figure size by 0.3 inches
figure_width_inch = 10 - 3; % Decreased width in inches
figure_height_inch = 8 - 3;  % Decreased height in inches

% Set figure size
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);
    %% #corr3: spd count and PANAS
        out.C1minC2 = out.spiCount(:,1,:)-out.spiCount(:,2,:);
        %% load PANAS
        panas=readtable('negPANAS_cng_emo.csv');
        panas = panas(:,[2:end])
        %convert to matrix
        panas = table2array(panas)        
        %% correlation accounting for multiple comparisons with cluster statistics count and panas change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = panas'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 9;


        figure('Name',sprintf('%s power'));
        idx = 1;

       % for iTime = 1 %: numInt       
            %.. plot        
            pltData         = [];
            pltData.label   = out.def.label;
            pltData.dimord  = 'chan_time';
            pltData.time    = 0;
            pltData.avg     = squeeze(out.rhoval);

            tfg.highlightchannel    = out.def.label(out.mask);
            ft_topoplotER(tfg,pltData);

            colormap(gca,hvn_cmap_coolwarm);
            colorbar
            title('Correlation: spd count mean change (E-N) and PANAS')
%             
    %% #corr4: spd count and sam
        out.C1minC2 = out.spiCount(:,1,:)-out.spiCount(:,2,:);
        %% load sam
        sam=readtable('change_sam.csv');
        sam = sam(:,[2:end])
        %convert to matrix
        sam = table2array(sam)
        %% correlation accounting for multiple comparisons with cluster statistics count and sam change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = sam'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 9;


        figure('Name',sprintf('%s power'));
        idx = 1;

       % for iTime = 1 %: numInt       
            %.. plot        
            pltData         = [];
            pltData.label   = out.def.label;
            pltData.dimord  = 'chan_time';
            pltData.time    = 0;
            pltData.avg     = squeeze(out.rhoval);

            tfg.highlightchannel    = out.def.label(out.mask);
            ft_topoplotER(tfg,pltData);

            colormap(gca,hvn_cmap_coolwarm);
            colorbar
            title('Correlation: spd count mean change (E-N) and sam')
%           
    %% #corr5: spd count and panas ipt
        out.C1minC2 = out.spiCount(:,1,:)-out.spiCount(:,2,:);
        %% load panas change
        %read 
        d_int=readtable('panas_ipt_fu.csv');
        d_int = d_int(:,[2:end]);


        %convert to matrix
        emo_id = table2array(d_int);
        %% correlation accounting for multiple comparisons with cluster statistics count and sam change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = emo_id'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all    
             %% plot results
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 30;  % Increase highlight size for better visibility

% Create figure
figure('Name',sprintf('%s power'));

% Prepare data
pltData         = [];
pltData.label   = out.def.label;
pltData.dimord  = 'chan_time';
pltData.time    = 0;
pltData.avg     = squeeze(out.rhoval);

% Highlight selected channels
tfg.highlightchannel = out.def.label(out.mask);

% Plot the topoplot
ft_topoplotER(tfg, pltData);

% Set colormap and colorbar
colormap(gca, hvn_cmap_coolwarm);
cbar = colorbar;  % Create the colorbar and capture its handle

% Set 5 ticks evenly spaced along the colorbar
cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

% Format tick labels to one decimal place
cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

% Increase the font size of the colorbar tick labels
cbar.FontSize = 16;  % Adjust this value to your desired font size

% Add title
title('Correlation: spd count mean change (E-N) and negative affect');

% Decrease figure size by 0.3 inches
figure_width_inch = 10 - 3; % Decreased width in inches
figure_height_inch = 8 - 3;  % Decreased height in inches

% Set figure size
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);


    %% diff: spd thres between E and N
    % inPwr = out.spiThres;
        numSub  = 22;
            
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'depsamplesT';
        sfg.method              = 'montecarlo';
        sfg.tail                = 0;                    % zweiseitig
        sfg.alpha               = 0.05; 
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100;
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;

        sfg.design(1,1:2*numSub) = [ones(1,numSub) 2*ones(1,numSub)];
        sfg.design(2,1:2*numSub) = [1:numSub 1:numSub];

        sfg.ivar = 1; % independent variable
        sfg.uvar = 2; % subject numbers


        tmpData = cell(numCond,numSub);
        for iCond = 1 : numCond
            for iSub = 1 : numSub
                tmpData{iCond,iSub}.time     = 0; 
                tmpData{iCond,iSub}.label    = out.def.label;
                tmpData{iCond,iSub}.dimord   = 'chan_time';
                tmpData{iCond,iSub}.avg      = squeeze(out.spiThres(iSub,iCond,:)); 
                                               
            end
        end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{1,:},tmpData{2,:});
    
        out.tval = tmpStats.stat;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask; 
        clear tmpStats      
        %% plot results
    tfg                 = [];
    tfg.layout          = inMont.lay;
    tfg.comment         = 'no';
    tfg.highlight       = 'on';
    tfg.highlightsymbol = '.';
    tfg.highlightcolor  = [1 1 0];
    tfg.highlightsize   = 9;

    figure %('Name',sprintf('%s power',out.def.band{iBand,2}));
    idx = 1;

   % for iTime = 1 %: numInt       
        %.. plot condition 1
        subplot(1,3,idx); 
        pltData         = [];
        pltData.label   = out.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(out.grdavg.spiThres(1,:));
        
        tfg.highlightchannel    = [];
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title({'Spd threshold:         ' 'Emotional (cond 1)'})         
        idx = idx + 1;
        
        %.. plot condition 2
        subplot(1,3,idx);      
        pltData         = [];
        pltData.label   = out.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(out.grdavg.spiThres(2,:));
        
        tfg.highlightchannel    = [];
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Neutral (cond 2)')        
        idx = idx + 1;
               
        %.. plot difference
        subplot(1,3,idx);        
        pltData         = [];
        pltData.label   = out.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(out.grdavg.spiThres(1,:)-out.grdavg.spiThres(2,:));
        
        tfg.highlightchannel    = out.def.label(out.mask);
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Difference')       
        idx = idx + 1;
        
    %% corr1: spd thres and intru
    % calc spd thres change (emotional c1 - neutral c2)
    out.C1minC2 = out.spiThres(:,1,:)-out.spiThres(:,2,:);
        %% load diary intrusion vals 
        d_int=readtable('intrusion_diary_sum_spd.csv');
        d_int = d_int(:,[2:end]);
        %convert to matrix
        emo_id = table2array(d_int);
        %% intrusion diary and spd thres change correlation accounting for multiple comparisons with cluster statistics:
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = emo_id'; % hier 22 werte der emo 1 rein
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
            for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));
            end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all
    %% corr2: t spd thres and HR
        out.C1minC2 = out.spiThres(:,1,:)-out.spiThres(:,2,:);
        %% load hr vals 
        hr=readtable('hr_mean_7-9_spd.csv');
        hr = hr(:,[2:end])
        %convert to matrix
        hr = table2array(hr)

        out.C1minC2
        %adapt spd file to hr file subjects
        out.C1minC2r = out.C1minC2([2:6,8,10:22],:)
      '-r600');
%         
        %% t correlation accounting for multiple comparisons with cluster statistics dens and hr change:
        %create dataset adapted to hr
        out.C1minC2a=out.C1minC2([2:6 8 10:22],:,:);
       
        numSub  = 19;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 1000; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = hr'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,19);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2a(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 9;


        figure('Name',sprintf('%s power'));
        idx = 1;

           
            %.. plot        
            pltData         = [];
            pltData.label   = out.def.label;
            pltData.dimord  = 'chan_time';
            pltData.time    = 0;
            pltData.avg     = squeeze(out.rhoval);

            tfg.highlightchannel    = out.def.label(out.mask);
            ft_topoplotER(tfg,pltData);

            colormap(gca,hvn_cmap_coolwarm);
            colorbar
            title('Correlation: spd thres mean change (E-N) and HR')        
    %% #corr3: spd thres and PANAS
        out.C1minC2 = out.spiThres(:,1,:)-out.spiThres(:,2,:);
        %% load PANAS
        panas=readtable('negPANAS_cng_emo_no18.csv');
        panas = panas(:,[2:end])
        %convert to matrix
        panas = table2array(panas)        
        %% correlation accounting for multiple comparisons with cluster statistics thres and panas change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = panas'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 9;


        figure('Name',sprintf('%s power'));
        idx = 1;

       % for iTime = 1 %: numInt       
            %.. plot        
            pltData         = [];
            pltData.label   = out.def.label;
            pltData.dimord  = 'chan_time';
            pltData.time    = 0;
            pltData.avg     = squeeze(out.rhoval);

            tfg.highlightchannel    = out.def.label(out.mask);
            ft_topoplotER(tfg,pltData);

            colormap(gca,hvn_cmap_coolwarm);
            colorbar
            title('Correlation: spd thres mean change (E-N) and PANAS')
            print(['/Volumes/study_drive/tfp_final_analyses/plots/1_corr_spd_thres_MeanChange_panas.png'] , '-dpng', '-r600');
    %% #corr4: spd thres and sam
        out.C1minC2 = out.spiThres(:,1,:)-out.spiThres(:,2,:);
        %% load sam
        sam=readtable('change_sam.csv');
        sam = sam(:,[2:end])
        %convert to matrix
        sam = table2array(sam)       
        %% correlation accounting for multiple comparisons with cluster statistics thres and sam change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = sam'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,:));
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;    
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 9;


        figure('Name',sprintf('%s power'));
        idx = 1;

       % for iTime = 1 %: numInt       
            %.. plot        
            pltData         = [];
            pltData.label   = out.def.label;
            pltData.dimord  = 'chan_time';
            pltData.time    = 0;
            pltData.avg     = squeeze(out.rhoval);

            tfg.highlightchannel    = out.def.label(out.mask);
            ft_topoplotER(tfg,pltData);

            colormap(gca,hvn_cmap_coolwarm);
            colorbar
            title('Correlation: spd thres mean change (E-N) and sam')
            print(['/Volumes/study_drive/tfp_final_analyses/plots/1_corr_spd_thres_MeanChange_sam.png'] , '-dpng', '-r600');
            
%% SWA part: Load Data and Preprocess
%============================================================================================

    % Path to preprocessed spectral power data (replace with correct path)
    filPwr = fullfile(dataDir, 'tfp_spectralana.mat');   
    
    % montage
    inMont = load(filMont);
    inPwr  = load(filPwr);

    % General parameters
    numSub  = 22;   % N
    numCond = 2;    % Gruppen
    numCh   = 63;   % channel
    numBand = 2;    % frequency bands
    numTime = 4;    % time window, i.e. 1st cycle, 2nd cycle and entire night and first 10 min

    % output variable
    out = [];
    out.def.label       = ft_channelselection({'all'; '-AFp1'; '-M*'; '-*EOG'; '-EMG'; '-EKG'; '-SCR'; '-*dir'},inMont.elec.label);

    out.def.band        = {[0.5 4], 'swa';...
                           [12 18], 'fastSpi'};
    out.def.stage       = {'NREM'};
    out.def.condition   = {'trauma';'neutral'};
    out.def.time        = {'1st cycle'; '2nd cycle'; 'entire night';'1st 10 min'};

    out.dim.indiv = 'subject x condition x frequency band x time interval x channel';


    % initiate arrays for our results
    out.indiv = zeros(numSub,numCond,numBand,numTime,numCh);                    
    out.tval      = zeros(numBand,numTime,numCh);
    out.pval      = ones(numBand,numTime,numCh);
    out.mask      = zeros(numBand,numTime,numCh,'logical');
    %% diff: SWA between E and N  
%.. main loop
% hier muessen nun zwei loops hin, und zwar ueber die frequenzbaender,
% und das zeitfenster
for iBand = 1 : numBand
    for iTime = 1 : numTime
        currBand = out.def.band{iBand,1};                                       % select the current band limits
        idxBd  = arrayfun(@(x) nearest(inPwr.freq, x),currBand);              % extract the bins corresponding to the current frequency range
    
    
        % individual results
        out.indiv(:,:,iBand,iTime,:) = (squeeze(mean((inPwr.indiv(:,:,iTime,:,idxBd(1):idxBd(2))),5)));   % die idee hier ist fuer das jeweilige band und zeitfenster, welches gerade untersucht wird die frequenzen die entsprechenden frequenz-bins zu mitteln
  
        % statistical analyses between emo and neu
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'depsamplesT';
        sfg.method              = 'montecarlo';
        sfg.tail                = 0;                    % zweiseitig
        sfg.alpha               = 0.05; 
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100;
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;

        sfg.design(1,1:2*numSub) = [ones(1,numSub) 2*ones(1,numSub)];
        sfg.design(2,1:2*numSub) = [1:numSub 1:numSub];

        sfg.ivar = 1; % independent variable
        sfg.uvar = 2; % subject numbers


        tmpData = cell(numCond,numSub);
        for iCond = 1 : numCond
            for iSub = 1 : numSub
                tmpData{iCond,iSub}.time     = 0;
                tmpData{iCond,iSub}.label    = out.def.label;
                tmpData{iCond,iSub}.dimord   = 'chan_time';
                tmpData{iCond,iSub}.avg      = squeeze(out.indiv(iSub,iCond,iBand,iTime,:));
            end
        end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{1,:},tmpData{2,:});
    
        out.tval(iBand,iTime,:) = tmpStats.stat;
        out.pval(iBand,iTime,:) = tmpStats.prob;
        out.mask(iBand,iTime,:) = tmpStats.mask;
        
        clear tmpStats
    end     %% iTime
    
end         %% iBand


% grand average
% aufgrund deines designs, k�nnen wir den grandaverage zum plotten ganz ans
% Ende h�ngen. hier m�sst du "nur" �ber die probanden dimension von indiv
% mitteln
out.grdavg = squeeze(mean(out.indiv,1));    
    %% Compute Mean ± SEM for SWA (across channels and subjects)
    % Define indices for SWA and desired time window
    idxBand_SWA = 1;        % assuming [0.5–4 Hz] is first band
    idxTime = 3;            % assuming 'entire night' is third time window

    % Initialize results
    meanSWA = zeros(1, 2);     % [trauma, neutral]
    semSWA  = zeros(1, 2);

    for iCond = 1:2  % 1 = trauma, 2 = neutral
        % Get data: subjects × channels
        data = squeeze(out.indiv(:, iCond, idxBand_SWA, idxTime, :));  % size = [22 x channels]

        % Average across channels
        data_meanCh = mean(data, 2);  % size = [22 x 1], mean per subject

        % Compute group mean and SEM
        meanSWA(iCond) = mean(data_meanCh);
        semSWA(iCond)  = std(data_meanCh) / sqrt(size(data_meanCh, 1));
    end

    % Display results
    fprintf('SWA (0.5–4 Hz), Entire Night:\n');
    fprintf('Trauma condition:  Mean = %.4f, SEM = %.4f\n', meanSWA(1), semSWA(1));
    fprintf('Neutral condition: Mean = %.4f, SEM = %.4f\n', meanSWA(2), semSWA(2));   
    
    % Parameters
iBand = 1;   % SWA band
iTime = 3;   % 'entire night'

% Extract: subjects × channels
swaTrauma  = squeeze(out.indiv(:, 1, iBand, iTime, :));  % trauma condition
swaNeutral = squeeze(out.indiv(:, 2, iBand, iTime, :));  % neutral condition

% Average across channels per subject
swaTraumaAvg  = mean(swaTrauma, 2);  % [22 x 1]
swaNeutralAvg = mean(swaNeutral, 2); % [22 x 1]

% Paired t-test
[~, pval_swa, ~, stats_swa] = ttest(swaTraumaAvg, swaNeutralAvg);

% Display result
fprintf('\nPaired t-test for SWA Power (trauma vs. neutral):\n');
fprintf('t(%d) = %.3f, p = %.4f\n', stats_swa.df, stats_swa.tstat, pval_swa);   
    %% Save SWA values for suppl. Boxplot-Panelplot

% Mittelwert über Kanäle pro Person und Bedingung
swa_individual.trauma  = mean(swaTrauma, 2);    % [22 x 1]
swa_individual.neutral = mean(swaNeutral, 2);   % [22 x 1]

% In eine Struktur für den späteren Plot
SWA_Power_Data = [swa_individual.trauma, swa_individual.neutral];  % [22 x 2]

% Optional: Name setzen zur Wiederverwendung
SWA_labels = {'Trauma', 'Neutral'};

% Speichern
save('sleep_param_swa.mat', 'SWA_Power_Data', 'SWA_labels');
        %% plot result
% Create a figure
out.grdavg = squeeze(mean(out.indiv,1));


tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 9;


figure;

% Define the dimensions for the topoplots and colorbars
topoplot_width = 0.29;  % Width of each topoplot
topoplot_height = 0.6;  % Height of each topoplot
colorbar_width = 0.02;  % Width of each colorbar
colorbar_height = 0.35; % Match colorbar height to topoplot height

% Define spacing
spacing = 0.0026; % Space between plots and colorbars
%total_spacing = 0.08; % Total spacing between plots (including colorbars)

% Coordinates for the topoplots and colorbars
left = 0.04; % Starting position from left

% Calculate vertical position for colorbars to center them
colorbar_vertical_center = 0.1 + topoplot_height / 2 - colorbar_height / 2;

% Plot condition 1
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(out.grdavg(1,1,3,:));
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title({'SWA:         ' 'Emotional (cond 1)'})

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot condition 2
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(out.grdavg(2,1,3,:));
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Neutral (cond 2)')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot difference
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = out.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(out.grdavg(1,1,3,:)-out.grdavg(2,1,3,:));
tfg.highlightchannel = out.def.label(out.mask);
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Difference')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Adjust figure size to ensure everything fits
figure_width = 3 * (topoplot_width + colorbar_width + spacing) + spacing;
figure_height = topoplot_height + 0.3; % Increase height to fit titles and labels

% Set figure size in pixels
set(gcf, 'Position', [100, 100, figure_width * 100, figure_height * 100]);

% Save the figure
% Increase figure size in inches (for larger output)
figure_width_inch = 16; % Set the width in inches
figure_height_inch = 7; % Set the height in inches

% Set figure size in inches
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);
% Set output directory (adjust this if needed)
outputDir = fullfile('results', 'plots');
if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

% Save the figure in multiple formats
print(fullfile(outputDir, '1_diff_swa.png'), '-dpng', '-r600');
exportgraphics(gcf, fullfile(outputDir, '1_diff_swa.pdf'), 'ContentType', 'vector');
print(fullfile(outputDir, '1_diff_swa.svg'), '-dsvg');
   %% corr 1: swa and intru
        % calculate swa mean change (emotional c1 - neutral c2)
        out.C1minC2 = squeeze(out.indiv(:,1,1,:,:)-out.indiv(:,2,1,:,:));
        % load diary intrusion vals 
        d_int=readtable('intrusion_diary_sum_spd.csv');
        d_int = d_int(:,[2:end])
        %convert to matrix
        emo_id = table2array(d_int)    
        % intrusion diary and slope change correlation accounting for multiple comparisons with cluster statistics:
    for iBand = 1 %: numBand %brauche eigentlich nur SWA= 1
            %% statistical analyses between emo and neu
            sfg                     = [];
            sfg.channel             = out.def.label;
            sfg.parameter           = 'avg';
            sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
            sfg.method              = 'montecarlo';
            sfg.tail                = 0;                    % zweiseitig
            sfg.alpha               = 0.05;
            sfg.correctm            = 'cluster';
            sfg.numrandomization    = 100;
            sfg.neighbours          = inMont.neighbours;
            sfg.clusteralpha        = 0.05;
            sfg.clusterstatistic    = 'maxsum';
            sfg.correcttail         = 'alpha';
            sfg.minnbchan           = 1;
            sfg.type                = 'Spearman';

            sfg.design = emo_id'; % hier 23 werte der emo 1 rein
            sfg.ivar = 1; % independent variable


    tmpData = cell(1,22);
                for iSub = 1 : numSub
                    tmpData{iSub}.time     = 0; 
                    tmpData{iSub}.label    = out.def.label;
                    tmpData{iSub}.dimord   = 'chan_time';
                    tmpData{iSub}.avg      = squeeze(out.C1minC2(iSub,3,:));  %also ich möchte ja zwischen out.C1minC2(iSub,:)
                                                                               %und emo_i korrelieren aber ich vertehe nicht ganz was ich hier
                                                                               %dann korrekterweise einsetzen muss :/

                end

            tmpStats = ft_timelockstatistics(sfg,tmpData{:});

            out.rhoval = tmpStats.rho;
            out.pval = tmpStats.prob;
            out.mask = tmpStats.mask;

            %clear tmpStats

    end         %% iBand    
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 30;  % Increase highlight size for better visibility

        % Create figure
        figure('Name',sprintf('%s power'));

        % Prepare data
        pltData         = [];
        pltData.label   = out.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(out.rhoval);

        % Highlight selected channels
        tfg.highlightchannel = out.def.label(out.mask);

        % Plot the topoplot
        ft_topoplotER(tfg, pltData);

        % Set colormap and colorbar
        colormap(gca, hvn_cmap_coolwarm);
        cbar = colorbar;  % Create the colorbar and capture its handle

        % Set 5 ticks evenly spaced along the colorbar
        cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

        % Format tick labels to one decimal place
        cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

        % Increase the font size of the colorbar tick labels
        cbar.FontSize = 16;  % Adjust this value to your desired font size

        % Add title
        title('Correlation: SWA change (E-N) and intrusion diary');

        % Decrease figure size by 0.3 inches
        figure_width_inch = 10 - 3; % Decreased width in inches
        figure_height_inch = 8 - 3;  % Decreased height in inches

        % Set figure size
        set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);          
   %% corr 2: swa and HR 
        %% load hr vals 
        hr=readtable('hr_mean_7-9_spd.csv');
        hr = hr(:,[2:end])
        %convert to matrix
        hr = table2array(hr)
        
        %adapt spd file to hr file subjects
        out.C1minC2 = squeeze(out.indiv(:,1,1,3,:)-out.indiv(:,2,1,3,:));
        %(sub, cond, band, time, elec)

         out.C1minC2swahr =  out.C1minC2([2:6,8,10:22],:)     
        %% correlation accounting for multiple comparisons with cluster statistics dens and hr change:
      
        numSub  = 19;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 0;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 1000; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = hr'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,19);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(out.C1minC2swahr(iSub,:));%
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        %% plot results
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 30;  % Increase highlight size for better visibility

% Create figure
figure('Name',sprintf('%s power'));

% Prepare data
pltData         = [];
pltData.label   = out.def.label;
pltData.dimord  = 'chan_time';
pltData.time    = 0;
pltData.avg     = squeeze(out.rhoval);

% Highlight selected channels
tfg.highlightchannel = out.def.label(out.mask);

% Plot the topoplot
ft_topoplotER(tfg, pltData);

% Set colormap and colorbar
colormap(gca, hvn_cmap_coolwarm);
cbar = colorbar;  % Create the colorbar and capture its handle

% Set 5 ticks evenly spaced along the colorbar
cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

% Format tick labels to one decimal place
cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

% Increase the font size of the colorbar tick labels
cbar.FontSize = 16;  % Adjust this value to your desired font size

% Add title
title('Correlation: SWA mean change (E-N) and HR');

% Decrease figure size by 0.3 inches
figure_width_inch = 10 - 3; % Decreased width in inches
figure_height_inch = 8 - 3;  % Decreased height in inches
  %% #corr3: swa and panas ipt        
        %% load panas change
        %read 
        d_int=readtable('panas_ipt_fu.csv');
        d_int = d_int(:,[2:end]);


        %convert to matrix
        emo_id = table2array(d_int);
        %% correlation accounting for multiple comparisons with cluster statistics count and sam change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = out.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 0;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = emo_id'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = out.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze( out.C1minC2(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all       
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 30;  % Increase highlight size for better visibility

        % Create figure
        figure('Name',sprintf('%s power'));

        % Prepare data
        pltData         = [];
        pltData.label   = out.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(out.rhoval);

        % Highlight selected channels
        tfg.highlightchannel = out.def.label(out.mask);

        % Plot the topoplot
        ft_topoplotER(tfg, pltData);

        % Set colormap and colorbar
        colormap(gca, hvn_cmap_coolwarm);
        cbar = colorbar;  % Create the colorbar and capture its handle

        % Set 5 ticks evenly spaced along the colorbar
        cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

        % Format tick labels to one decimal place
        cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

        % Increase the font size of the colorbar tick labels
        cbar.FontSize = 16;  % Adjust this value to your desired font size

        % Add title
        title('Correlation: SWA change (E-N) and negative affect');

        % Decrease figure size by 0.3 inches
        figure_width_inch = 10 - 3; % Decreased width in inches
        figure_height_inch = 8 - 3;  % Decreased height in inches

       
%% SWA slope part:  Load Data and Preprocess
%============================================================================================

% Path to preprocessed spectral power data (replace with correct path)
filPwr22 = fullfile(dataDir, 'tfp_spectralana_2min_n222.mat');   

% montage
inMont = load(filMont);
inPwr22  = load(filPwr22);


%remove all 2 min intervals above 50 to be sure about that the max is within the first cycle 
inPwr22.indiv(1,:,:,1:1)
inPwr22.indiv = inPwr22.indiv(:,:,1:50,:,:)
inPwr22.indiv(1,:,:,1:1)

%intNum Variable auf max 50 kürzen (if > 50)
inPwr22.numInt(inPwr22.numInt>50) = 50

% General parameters
numSub  = 22;   % N ---> ADAPT?? <----
numCond = 2;    % Gruppen
numCh   = 63;   % channel
numBand = 2;    % frequency bands
numInt = 50;    % time window, i.e. 1st cycle, 2nd cycle and entire night and first 10 min

% Output variable
outSWA = [];
outSWA.def.label       = ft_channelselection({'all'; '-AFp1'; '-M*'; '-*EOG'; '-EMG'; '-EKG'; '-SCR'; '-*dir'},inMont.elec.label);
outSWA.def.band        = {[0.5 4], 'swa';...
                      [12 18], 'fastSpi'};
outSWA.def.stage       = {'NREM'};
outSWA.def.condition   = {'trauma';'neutral'};
outSWA.def.time        = {'Slope'}; 
outSWA.def.intervals   = {'2 min intervals within the first sleep cycle'};

outSWA.dim.indiv   = 'subject x condition x 2 min intervals x channel x frequency';
    

% initiate arrays for our results
outSWA.indiv = zeros(numSub,numCond,numBand,numInt,numCh);                    
outSWA.tval = zeros(numBand,numCh); 
outSWA.pval = ones(numBand,numCh);
outSWA.mask = zeros(numBand,numCh,'logical');

    for iBand = 1 : numBand
        currBand    = outSWA.def.band{iBand,1};                                      % select the current band limits
        idxBd       = arrayfun(@(x) nearest(inPwr22.freq, x),currBand);              % extract the bins corresponding to the current frequency range 
        tmpPwr      = (squeeze(mean((inPwr22.indiv(:,:,:,:,idxBd(1):idxBd(2))),5))); % die idee hier ist fuer das jeweilige band und zeitfenster, welches gerade untersucht 
                                                                                 % wird die frequenzen die entsprechenden frequenz-bins zu mitteln
    
% interpolation of nan values (if necessary) and extraction of maximum value and maximum position
% also tmpPwr ist eine 4d-matrix: subjects x condition x time x channel. Fuer jedes subject in jeder 
% condition gibt es unterschiedliche anzahl an 2-min intervallen, was wir später versuchen zu berück-
% sichtigen. Dann ist wichtig, dass fuer alle Kanaele die gleichen Zeitpunkte nan-werte haben. Das 
% vereinfacht alles naemlich. 
    
% zuerst loopen wir ueber alle probanden und bedingungen
    for iSub = 1 : numSub
        for iCond = 1 : numCond
            % um es uebersichtlicher zu haben, suchen wir uns fuer diesen
            % probanden und diese bedingung die daten raus und erhaltn eine
            % 2d-matrix: zeit x kanal
            tmpData = squeeze(tmpPwr(iSub,iCond,:,:));
            
            % interpolation
            % frage jetzt ab, ob die daten überhaupt nans beinhalten, sonst
            % tun wir nichts
            if sum(isnan(tmpData),'all') > 0
                idxNan = find(isnan(tmpData(:,1)));     % das sind die Zeitpunkte an denen wir nans haben. 
                                                        % Wichtig: es reicht sich nur den 1. kanal anzugucken
                
                tmpData(idxNan,:) = [];                                                 % entferne die Zeitpunkte mit nans
                dataInter         = interp1(setdiff(1:numInt,idxNan),tmpData,idxNan);   % interpoliere die fehlenden datenpunkte
                
                % setze nun die daten zusammen aus...
                outSWA.indiv(iSub,iCond,iBand,setdiff(1:numInt,idxNan),:)  = tmpData;      % den urspruenglichen werten ohne was zu interpolieren ist
                outSWA.indiv(iSub,iCond,iBand,idxNan,:)                    = dataInter;    % und die interpolierten werte an den jeweiligen stellen.
                
                % checke vorsichtshalber nochmal ob nan-werte enthalten sind
                if sum(isnan(outSWA.indiv(iSub,iCond,iBand,:,:)),'all') > 0
                      outSWA.indiv(isnan(outSWA.indiv(iSub,iCond,iBand,:,:)))=0;
%                     error('data should not have anymore nan-values!!')
                end
            else
                outSWA.indiv(iSub,iCond,iBand,:,:)  = tmpData;      % den urspruenglichen werten ohne was zu interpolieren ist
            end
            
            
  % maxima value and position
           % jetzt suchen wir für jeden probanden und jede bedingung sowie
           % jeden kanal das maximum in der power und an welcher stelle
           % sich dieses maximum befindet. eigentlich ist es egal, dass es
           % unterschiedliche 2-min intervalle gibt, aber ich habe es
           % trotzdem mal eingebaut.
           
           %set this value to zero because its an outlier:
%            plot(squeeze(out.indiv(22,2,1,:,44))) %other dataset with
%            n=23 was vp 23
%            plot(squeeze(outSWA.indiv(22,2,1,:,55)))
%            plot(squeeze(outSWA.indiv(5,1,1,:,36)))
%            plot(squeeze(outSWA.indiv(5,1,1,:,4)))
%            plot(squeeze(outSWA.indiv(9,1,1,:,62)))

           outSWA.indiv(5,1,1,34,36) = 0; %was 6
           outSWA.indiv(5,1,1,34,4) = 0;
           outSWA.indiv(22,2,1,25,44) =0; %was 23
           outSWA.indiv(22,2,1,25,55) =0;
           outSWA.indiv(10,1,1,9,62) =0; %was 9
%            
           [maxVal,maxPos] = max(outSWA.indiv(iSub,iCond,iBand,1:inPwr22.numInt(iSub,iCond),:),[],4);     % suche das maximum entlang der 4. dimension = Zeit
           [startVal] = (outSWA.indiv(iSub,iCond,iBand,1,:));     % suche das int 1 (start wert) 

           outSWA.maxPos(iSub,iCond,iBand,:) = squeeze(maxPos);
           outSWA.maxVal(iSub,iCond,iBand,:) = squeeze(maxVal);
           outSWA.startVal(iSub,iCond,iBand,:) = squeeze(startVal);
           outSWA.slope(iSub,iCond,iBand,:) = ((maxVal-startVal)./maxPos); 

        end
    end
end

% calculate slope change SWA (emotional c1 - neutral c2)
outSWA.C1minC2slope = squeeze(outSWA.slope(:,1,:,:)-outSWA.slope(:,2,:,:)); 
%'subject x condition x 2-min intervals x channel x frequency';

clearvars -except outREM outSWA inMont
% Parameters
iBand = 1;  % SWA band

% Initialize
swaSlopeMean = zeros(1, 2);  % [trauma, neutral]
swaSlopeSEM  = zeros(1, 2);

for iCond = 1:2  % 1 = trauma, 2 = neutral
    % Extract slope data: subjects × channels
    data = squeeze(outSWA.slope(:, iCond, iBand, :));  % size = [22 x 63]

    % Average across channels for each subject
    subjMeans = mean(data, 2);  % size = [22 x 1]

    % Compute group-level mean and SEM
    swaSlopeMean(iCond) = mean(subjMeans);
    swaSlopeSEM(iCond)  = std(subjMeans) / sqrt(length(subjMeans));
end

% Display results
fprintf('\nSWA Slope (0.5–4 Hz, First Sleep Cycle):\n');
fprintf('Trauma condition:  Mean = %.4f, SEM = %.4f\n', swaSlopeMean(1), swaSlopeSEM(1));
fprintf('Neutral condition: Mean = %.4f, SEM = %.4f\n', swaSlopeMean(2), swaSlopeSEM(2));

% Use the same data structure from before
iBand = 1;

% Extract: subjects × channels
traumaData  = squeeze(outSWA.slope(:, 1, iBand, :));  % trauma
neutralData = squeeze(outSWA.slope(:, 2, iBand, :));  % neutral

% Average across channels per subject
traumaAvg  = mean(traumaData, 2);   % size = [22 x 1]
neutralAvg = mean(neutralData, 2);  % size = [22 x 1]

% Paired t-test
[~, pval, ~, stats] = ttest(traumaAvg, neutralAvg);

% Display results
fprintf('\nPaired t-test for SWA Slope (trauma vs. neutral):\n');
fprintf('t(%d) = %.3f, p = %.4f\n', stats.df, stats.tstat, pval);
%% Save SWA slope Data for suppl. boxplot panel

% Mean across channels per subject and condition
swaSlope_individual.trauma  = mean(traumaData, 2);    % [22 x 1]
swaSlope_individual.neutral = mean(neutralData, 2);   % [22 x 1]

% % Save to struct for plotting
SWA_Slope_Data = [swaSlope_individual.trauma, swaSlope_individual.neutral];  % [22 x 2]

% Optional: Set name for reuse
SWA_Slope_labels = {'Trauma', 'Neutral'};

% Save
save('sleep_param_swa_slope.mat', 'SWA_Slope_Data', 'SWA_Slope_labels');
    %% SWA slope change between E and N   
%============================================================================================

% General parameters
numSub  = 22;   % N
numCond = 2;    % Gruppen
numCh   = 63;   % channel
numBand = 2;    % frequency bands
numInt = 50;    % time window, i.e. 1st cycle, 2nd cycle and entire night and first 10 min

for iBand = 1 %: numBand %brauche eigentlich nur SWA= 1  
        % statistical analyses between emo and neu
        sfg                     = [];
        sfg.channel             = outSWA.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'depsamplesT';
        sfg.method              = 'montecarlo';
        sfg.tail                = 0;                    % zweiseitig
        sfg.alpha               = 0.05;%0.05
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100;
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;

        sfg.design(1,1:2*numSub) = [ones(1,numSub) 2*ones(1,numSub)];
        sfg.design(2,1:2*numSub) = [1:numSub 1:numSub];

        sfg.ivar = 1; % independent variable
        sfg.uvar = 2; % subject numbers


        tmpData = cell(numCond,numSub);
        for iCond = 1 : numCond
            for iSub = 1 : numSub
                tmpData{iCond,iSub}.time     = 0; 
                tmpData{iCond,iSub}.label    = outSWA.def.label;
                tmpData{iCond,iSub}.dimord   = 'chan_time';
                tmpData{iCond,iSub}.avg      = squeeze(outSWA.slope(iSub,iCond,iBand,:));                                
            end
        end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{1,:},tmpData{2,:});
    
        outSWA.tval(iBand,:) = tmpStats.stat;
        outSWA.pval(iBand,:) = tmpStats.prob;
        outSWA.mask(iBand,:) = tmpStats.mask;
        
        clear tmpStats
    
end         %% iBand



% Grand average
% aufgrund deines designs, k�nnen wir den grandaverage zum plotten ganz ans
% Ende h�ngen. hier m�sst du "nur" �ber die probanden dimension von indiv
% mitteln
outSWA.grdavg = squeeze(mean(outSWA.slope,1));


% plot results
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 9;

for iBand = 1 %: numBand nur SWA
    figure('Name',sprintf('%s power',outSWA.def.band{iBand,2}));

    idx = 1;

   % for iTime = 1 %: numInt       
        %.. plot condition 1
        subplot(1,3,idx); 
        pltData         = [];
        pltData.label   = outSWA.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(outSWA.grdavg(1,iBand,:));
        
        tfg.highlightchannel    = [];
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Emotional Cond 1')
        idx = idx + 1;
        
        %.. plot condition 2
        subplot(1,3,idx);
        pltData         = [];
        pltData.label   = outSWA.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(outSWA.grdavg(2,iBand,:));
        
        tfg.highlightchannel    = [];
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Neutral Cond 2')
        idx = idx + 1;
        
        %.. plot difference
        subplot(1,3,idx);
        pltData         = [];
        pltData.label   = outSWA.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(outSWA.grdavg(1,iBand,:)-outSWA.grdavg(2,iBand,:));
        
        tfg.highlightchannel    = outSWA.def.label(outSWA.mask(iBand,:));
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Difference')
        idx = idx + 1;
        
end



% Create a figure


tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 30;


figure;

% Define the dimensions for the topoplots and colorbars
topoplot_width = 0.29;  % Width of each topoplot
topoplot_height = 0.6;  % Height of each topoplot
colorbar_width = 0.02;  % Width of each colorbar
colorbar_height = 0.35; % Match colorbar height to topoplot height

% Define spacing
spacing = 0.0026; % Space between plots and colorbars
%total_spacing = 0.08; % Total spacing between plots (including colorbars)

% Coordinates for the topoplots and colorbars
left = 0.04; % Starting position from left

% Calculate vertical position for colorbars to center them
colorbar_vertical_center = 0.1 + topoplot_height / 2 - colorbar_height / 2;

% Plot condition 1
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = outSWA.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(outSWA.grdavg(1,1,:));
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title({'SWA slope:         ' 'Emotional (cond 1)'})

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot condition 2
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = outSWA.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(outSWA.grdavg(2,1,:));
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Neutral (cond 2)')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot difference
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = outSWA.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(outSWA.grdavg(1,1,:)-outSWA.grdavg(2,1,:));
tfg.highlightchannel = outSWA.def.label(outSWA.mask(1,:));
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Difference')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Adjust figure size to ensure everything fits
figure_width = 3 * (topoplot_width + colorbar_width + spacing) + spacing;
figure_height = topoplot_height + 0.3; % Increase height to fit titles and labels

% Set figure size in pixels
set(gcf, 'Position', [100, 100, figure_width * 100, figure_height * 100]);

% Save the figure
% Increase figure size in inches (for larger output)
figure_width_inch = 16; % Set the width in inches
figure_height_inch = 7; % Set the height in inches

% Set figure size in inches
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);
  %% corr1: swa slope and intrusion
        % load diary intrusion vals 
        d_int=readtable('intrusion_diary_sum_spd.csv');
        d_int = d_int(:,[2:end]);
        %convert to matrix
        emo_id = table2array(d_int);
        %% intrusion diary and swa slope change correlation accounting for multiple comparisons with cluster statistics:
        sfg                     = [];
        sfg.channel             = outSWA.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = emo_id'; % hier 22 werte der emo 1 rein
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
            for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = outSWA.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                
                tmpData{iSub}.avg      = squeeze(outSWA.C1minC2slope(iSub,:));%korrekte Var?
                                  
            end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all
         %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 30;  % Increase highlight size for better visibility

        % Create figure
        figure('Name',sprintf('%s power'));

        % Prepare data
        pltData         = [];
        pltData.label   = outSWA.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(out.rhoval);

        % Highlight selected channels
        tfg.highlightchannel = outSWA.def.label(out.mask);

        % Plot the topoplot
        ft_topoplotER(tfg, pltData);

        % Set colormap and colorbar
        colormap(gca, hvn_cmap_coolwarm);
        cbar = colorbar;  % Create the colorbar and capture its handle

        % Set 5 ticks evenly spaced along the colorbar
        cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

        % Format tick labels to one decimal place
        cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

        % Increase the font size of the colorbar tick labels
        cbar.FontSize = 16;  % Adjust this value to your desired font size

        % Add title
        title('Correlation: SWA slope change (E-N) and intrusion diary');

        % Decrease figure size by 0.3 inches
        figure_width_inch = 10 - 3; % Decreased width in inches
        figure_height_inch = 8 - 3;  % Decreased height in inches

        % Set figure size
        set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);               
  %% corr2: swa slope and HR
        %% load hr vals 
        hr=readtable('hr_mean_7-9_spd.csv');
        hr = hr(:,[2:end])
        %convert to matrix
        hr = table2array(hr)
        
        %adapt spd file to hr file subjects
        outSWA.C1minC2sloper = outSWA.C1minC2slope([2:6,8,10:22],:) 
        %% correlation accounting for multiple comparisons with cluster statistics dens and hr change:
      
        numSub  = 19;
        
        sfg                     = [];
        sfg.channel             = outSWA.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 1000; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = hr'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,19);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = outSWA.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(outSWA.C1minC2sloper(iSub,:));%
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        outSWA.rhoval = tmpStats.rho;
        outSWA.pval = tmpStats.prob;
        outSWA.mask = tmpStats.mask;              
        %% plot results
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 30;  % Increase highlight size for better visibility

% Create figure
figure('Name',sprintf('%s power'));

% Prepare data
pltData         = [];
pltData.label   = outSWA.def.label;
pltData.dimord  = 'chan_time';
pltData.time    = 0;
pltData.avg     = squeeze(outSWA.rhoval);

% Highlight selected channels
tfg.highlightchannel = outSWA.def.label(outSWA.mask);

% Plot the topoplot
ft_topoplotER(tfg, pltData);

% Set colormap and colorbar
colormap(gca, hvn_cmap_coolwarm);
cbar = colorbar;  % Create the colorbar and capture its handle

% Set 5 ticks evenly spaced along the colorbar
cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

% Format tick labels to one decimal place
cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

% Increase the font size of the colorbar tick labels
cbar.FontSize = 16;  % Adjust this value to your desired font size

% Add title
title('Correlation: SWA slope mean change (E-N) and HR');

% Decrease figure size by 0.3 inches
figure_width_inch = 10 - 3; % Decreased width in inches
figure_height_inch = 8 - 3;  % Decreased height in inches

% Set figure size
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);
  %% #corr3: swa slope and panas ipt        
        %% load panas change
        %read 
        d_int=readtable('panas_ipt_fu.csv');
        d_int = d_int(:,[2:end]);


        %convert to matrix
        emo_id = table2array(d_int);
       
%            
        %% correlation accounting for multiple comparisons with cluster statistics count and sam change:
        numSub  = 22;
        
        sfg                     = [];
        sfg.channel             = outSWA.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = emo_id'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,22);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = outSWA.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(outSWA.C1minC2slope(iSub,:));%korrekte Var?
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        outSWA.rhoval = tmpStats.rho;
        outSWA.pval = tmpStats.prob;
        outSWA.mask = tmpStats.mask;
        
        %clear tmpStats
    
        %end         %% iBand

        %clear all, close all       
        %% plot results
        tfg                 = [];
        tfg.layout          = inMont.lay;
        tfg.comment         = 'no';
        tfg.highlight       = 'on';
        tfg.highlightsymbol = '.';
        tfg.highlightcolor  = [1 1 0];
        tfg.highlightsize   = 30;  % Increase highlight size for better visibility

        % Create figure
        figure('Name',sprintf('%s power'));

        % Prepare data
        pltData         = [];
        pltData.label   = outSWA.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(out.rhoval);

        % Highlight selected channels
        tfg.highlightchannel = outSWA.def.label(out.mask);

        % Plot the topoplot
        ft_topoplotER(tfg, pltData);

        % Set colormap and colorbar
        colormap(gca, hvn_cmap_coolwarm);
        cbar = colorbar;  % Create the colorbar and capture its handle

        % Set 5 ticks evenly spaced along the colorbar
        cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

        % Format tick labels to one decimal place
        cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

        % Increase the font size of the colorbar tick labels
        cbar.FontSize = 16;  % Adjust this value to your desired font size

        % Add title
        title('Correlation: SWA slope change (E-N) and negative affect');

        % Decrease figure size by 0.3 inches
        figure_width_inch = 10 - 3; % Decreased width in inches
        figure_height_inch = 8 - 3;  % Decreased height in inches

        % Set figure size
        set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);


%% Theta part:  Load Data and Preprocess
%============================================================================================

clear
ft_defaults

%Timekeeping
scrptSta = tic;
%% Define file and directory paths
% Update the paths below to reflect your local folder structure before running

% Directory paths
dirData  = fullfile('your', 'path', 'to', 'data');         % Folder containing all input data (.mat, .csv)
dirSave  = fullfile('your', 'path', 'to', 'save');         % Folder for saving processed results
dirPlots = fullfile('your', 'path', 'to', 'plots');        % Folder for exporting plots
dirMont  = fullfile('your', 'path', 'to', 'montage');      % Folder containing the montage file

% File paths
filPwr   = fullfile(dirData,  'tfp_spectralana_rem222.mat');       % REM theta spectral power data
filSave  = fullfile(dirSave,  'traumaFilm_bandpwr.mat');           % Output file for band power data
filMont  = fullfile(dirMont,  'tfp_mont.mat');                     % Electrode montage

% montage
inMont = load(filMont);
inPwr  = load(filPwr);

% the .mat file contains mean values for the 1st cycle, 2nd cycle, entire night and for the 1st 10min.
% we want to limit the data set to only the entire night 
inPwr.indiv(1,1,:,1:1)
inPwr.indiv = inPwr.indiv(:,:,3,:,:) %nur 3 = entire nnight
inPwr.indiv(1,1,:,1:1)

% General parameters
numSub  = 22;   % N
numCond = 2;    % Gruppen (emo vs neutral)
numCh   = 63;   % channel
numBand = 2;    % frequency bands, see below
numTime = 1;    % time window, i.e. 1st cycle, 2nd cycle and entire night and first 10 min

% output variable
outREM = [];
outREM.def.label       = ft_channelselection({'all'; '-AFp1'; '-M*'; '-*EOG'; '-EMG'; '-EKG'; '-SCR'; '-*dir'},inMont.elec.label);

outREM.def.band        = {[4.25 8], 'theta';...
                       [4.75 8], 'theta2'}; %andere ranges [4.25 8], 'clarathet'}; 5-8
outREM.def.stage       = {'REM'};
outREM.def.condition   = {'trauma';'neutral'};
outREM.def.time        = {'entire night'};

outREM.dim.indiv = 'subject x condition x frequency band x time interval x channel';
    

% initiate arrays for our results
outREM.indiv = zeros(numSub,numCond,numBand,numTime,numCh);                    
outREM.tval      = zeros(numBand,numTime,numCh);
outREM.pval      = ones(numBand,numTime,numCh);
outREM.mask      = zeros(numBand,numTime,numCh,'logical');

% main loops
% zwei loops hin, und zwar ueber die frequenzbaender und das zeitfenster
for iBand = 1 : numBand
    for iTime = 1 : numTime
        currBand = outREM.def.band{iBand,1};                                       % select the current band limits
        idxBd  = arrayfun(@(x) nearest(inPwr.freq, x),currBand);              % extract the bins corresponding to the current frequency range
    
    
        % individual results
        outREM.indiv(:,:,iBand,iTime,:) = (squeeze(mean((inPwr.indiv(:,:,iTime,:,idxBd(1):idxBd(2))),5)));   % die idee hier ist fuer das jeweilige band und zeitfenster, welches gerade untersucht wird die frequenzen die entsprechenden frequenz-bins zu mitteln
 end     %% iTime
end         %% iBand

% calculate theta mean change (emotional c1 - neutral c2)
  outREM.C1minC2 = squeeze(outREM.indiv(:,1,1,1,:)-outREM.indiv(:,2,1,1,:));
  
% mark, remove and interpolate outliers (2.5 median IQRs) 
TF = isoutlier(outREM.C1minC2,'median','ThresholdFactor', 2.5); %to change the default (3) to 2.5 std.abw.

%how many outlier are in each column (each column is one night)?
S = sum(TF)

%plot to see the number of outliers better
nbins = 24;
sum(TF)
histogram(sum(TF),nbins) %visualizes number of outliers per night

%if you want to fill linear:
outREM.C1minC2int = filloutliers(outREM.C1minC2,'linear','ThresholdFactor', 2.5)
% figure
% hist(outREM.C1minC2int)
% figure
% hist(outREM.C1minC2)
    %% Theta change between E and N
        sfg                     = [];
        sfg.channel             = outREM.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'depsamplesT';
        sfg.method              = 'montecarlo';
        sfg.tail                = 1;                    % zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100;
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.design(1,1:2*numSub) = [ones(1,numSub) 2*ones(1,numSub)];
        sfg.design(2,1:2*numSub) = [1:numSub 1:numSub];

        sfg.ivar = 1; % independent variable
        sfg.uvar = 2; % subject numbers

        tmpData = cell(numCond,numSub);
        for iCond = 1 : numCond
            for iSub = 1 : numSub
                tmpData{iCond,iSub}.time     = 0;
                tmpData{iCond,iSub}.label    = outREM.def.label;
                tmpData{iCond,iSub}.dimord   = 'chan_time';
                tmpData{iCond,iSub}.avg      = squeeze(outREM.indiv(iSub,iCond,iBand,iTime,:));
            end
        end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{1,:},tmpData{2,:});
    
        outREM.tval(iBand,iTime,:) = tmpStats.stat;
        outREM.pval(iBand,iTime,:) = tmpStats.prob;
        outREM.mask(iBand,iTime,:) = tmpStats.mask;
        
        clear tmpStats
%     end     %% iTime
% end         %% iBand


% grand average
outREM.grdavg = squeeze(mean(outREM.indiv,1));

% plot results
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 9;

for iBand = 1 %: numBand nur theta
    figure('Name',sprintf('%s power',outREM.def.band{iBand,2}));
    idx = 1;

   % for iTime = 1 %: numInt       
        %.. plot condition 1
        subplot(1,3,idx); 
        pltData         = [];
        pltData.label   = outREM.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(outREM.grdavg(1,iBand,:));
        
        tfg.highlightchannel    = [];
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Emotional (cond 1)') 
        idx = idx + 1;
        
        %.. plot condition 2
        subplot(1,3,idx);
        pltData         = [];
        pltData.label   = outREM.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(outREM.grdavg(2,iBand,:));
        
        tfg.highlightchannel    = [];
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Neutral (cond 2)')
        
        idx = idx + 1;
        
        %.. plot difference
        subplot(1,3,idx);
        pltData         = [];
        pltData.label   = outREM.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(outREM.grdavg(1,iBand,:)-outREM.grdavg(2,iBand,:));
        
        tfg.highlightchannel    = outREM.def.label(outREM.mask(iBand,:));
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Difference')
        idx = idx + 1;
        

end
% clearvars -except outREM     %deletes all variables except X in workspace

% Create a figure


tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 9;


figure;

% Define the dimensions for the topoplots and colorbars
topoplot_width = 0.29;  % Width of each topoplot
topoplot_height = 0.6;  % Height of each topoplot
colorbar_width = 0.02;  % Width of each colorbar
colorbar_height = 0.35; % Match colorbar height to topoplot height

% Define spacing
spacing = 0.0026; % Space between plots and colorbars
%total_spacing = 0.08; % Total spacing between plots (including colorbars)

% Coordinates for the topoplots and colorbars
left = 0.04; % Starting position from left

% Calculate vertical position for colorbars to center them
colorbar_vertical_center = 0.1 + topoplot_height / 2 - colorbar_height / 2;

% Plot condition 1
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = outREM.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(outREM.grdavg(1,iBand,:));
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title({'Theta:         ' 'Emotional (cond 1)'})

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot condition 2
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = outREM.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(outREM.grdavg(2,iBand,:));
tfg.highlightchannel = [];
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Neutral (cond 2)')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Plot difference
left = left + topoplot_width + colorbar_width + spacing; % Move to the next position
subplot('Position', [left, 0.1, topoplot_width, topoplot_height]); % Adjust position and size
pltData = [];
pltData.label = outREM.def.label;
pltData.dimord = 'chan_time';
pltData.time = 0;
pltData.avg = squeeze(outREM.grdavg(1,iBand,:)-outREM.grdavg(2,iBand,:));
tfg.highlightchannel = outREM.def.label(outREM.mask);
ft_topoplotER(tfg, pltData);
colormap(gca, hvn_cmap_coolwarm);
title('Difference')

% Add the colorbar
colorbar('Position', [left + topoplot_width + spacing, colorbar_vertical_center, colorbar_width, colorbar_height]);

% Adjust figure size to ensure everything fits
figure_width = 3 * (topoplot_width + colorbar_width + spacing) + spacing;
figure_height = topoplot_height + 0.3; % Increase height to fit titles and labels

% Set figure size in pixels
set(gcf, 'Position', [100, 100, figure_width * 100, figure_height * 100]);

% Save the figure
% Increase figure size in inches (for larger output)
figure_width_inch = 16; % Set the width in inches
figure_height_inch = 7; % Set the height in inches
    %% Mean SEM theta
    % Parameters
iBand = 1;     % Index for theta band [4.25–8 Hz]
iTime = 1;     % 'entire night'

% Initialize
thetaMean = zeros(1, 2);  % [trauma, neutral]
thetaSEM  = zeros(1, 2);

for iCond = 1:2  % 1 = trauma, 2 = neutral
    % Extract: subjects × channels
    data = squeeze(outREM.indiv(:, iCond, iBand, iTime, :));  % size = [22 x 63]

    % Average across channels for each subject
    subjMeans = mean(data, 2);  % size = [22 x 1]

    % Compute group-level mean and SEM
    thetaMean(iCond) = mean(subjMeans);
    thetaSEM(iCond)  = std(subjMeans) / sqrt(length(subjMeans));
end

% Display results
fprintf('\nTheta Power (4.25–8 Hz) during REM Sleep - Entire Night:\n');
fprintf('Trauma condition:  Mean = %.4f, SEM = %.4f\n', thetaMean(1), thetaSEM(1));
fprintf('Neutral condition: Mean = %.4f, SEM = %.4f\n', thetaMean(2), thetaSEM(2));

% Select theta band and entire night
iBand = 1;
iTime = 1;

% Extract: subjects × channels
thetaTrauma  = squeeze(outREM.indiv(:, 1, iBand, iTime, :));  % trauma
thetaNeutral = squeeze(outREM.indiv(:, 2, iBand, iTime, :));  % neutral

% Average across channels for each subject
thetaTraumaAvg  = mean(thetaTrauma, 2);
thetaNeutralAvg = mean(thetaNeutral, 2);

% Paired t-test
[~, pval_theta, ~, stats_theta] = ttest(thetaTraumaAvg, thetaNeutralAvg);

% Display results
fprintf('\nPaired t-test for REM Theta Power (trauma vs. neutral):\n');
fprintf('t(%d) = %.3f, p = %.4f\n', stats_theta.df, stats_theta.tstat, pval_theta);
    %% Save per-subject theta power values (for suppl. panel plot visualization)

% Mittelwert über Kanäle pro Person und Bedingung
theta_individual.trauma  = mean(thetaTrauma, 2);    % [22 x 1]
theta_individual.neutral = mean(thetaNeutral, 2);   % [22 x 1]

% Zusammenfassen in ein Array [22 x 2]
REM_Theta_Data = [theta_individual.trauma, theta_individual.neutral];

% Optional: Labels für Übersicht
REM_Theta_labels = {'Trauma', 'Neutral'};

% Speichern
save('sleep_param_theta.mat', 'REM_Theta_Data', 'REM_Theta_labels');
    %% Theta correlation: Mean theta change and intrusions  
%============================================================================================%  load diary intrusion vals

%read intrusions
d_int=readtable('intrusion_diary_sum_spd.csv');

d_int = d_int(:,[2:end]);
%convert to matrix
emo_id = table2array(d_int);

%General parameters
numSub  = 22;   % N
numCond = 2;    % Gruppen
numCh   = 63;   % channel
numBand = 2;    % frequency bands
numTime = 1;    % time window, i.e. 1st cycle, 2nd cycle and entire night and first 10 min

%conventional correlation       
    for n=1:63
        [rho(1,n),pval(1,n)] = corr(outREM.C1minC2int(:,n),emo_id, 'Type','Spearman', 'rows','complete');
    end

    A = find(pval<0.05)
    
    %scatter plots  
    
    
    figure
    scatter(outREM.C1minC2int(:,59),emo_id);
    lsline
    xlabel('theta change (e-n) pz', 'FontSize', 20)
    ylabel('Intrusion diary sum ', 'FontSize', 20)

    figure
    scatter(outREM.C1minC2int(:,32),emo_id);
    lsline
    xlabel('theta change (e-n) fc5', 'FontSize', 20)
    ylabel('Intrusion diary sum ', 'FontSize', 20)
            
% statistical analyses fieldtrip
        sfg                     = [];
        sfg.channel             = outREM.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = -1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100;
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson       
        sfg.design = emo_id'; % hier 23 werte der emo 1 rein
        sfg.ivar = 1; % independent variable

tmpData = cell(1,22);
            for iSub = 1 : 22
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = outREM.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(outREM.C1minC2int(iSub,:));                                 
            end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        outREM.rhoval = tmpStats.rho;
        outREM.pval = tmpStats.prob;
        outREM.mask = tmpStats.mask;
       
        %clear tmpStats    
%end         %% iBand


% plot theta intrusions
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 9;

for iBand = 1 %: numBand nur theta
    figure('Name',sprintf('%s power',outREM.def.band{iBand,2}));

    idx = 1;
   % for iTime = 1 %: numInt       
        %.. plot condition 1        
        pltData         = [];
        pltData.label   = outREM.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(outREM.rhoval); 
        tfg.highlightchannel    = outREM.def.label(outREM.mask);
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Correlation: Theta mean change (E-N) and Intrusion diary')
        

end
    %% plot results
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 30;  % Increase highlight size for better visibility

% Create figure
figure('Name',sprintf('%s power'));

% Prepare data
pltData         = [];
pltData.label   = outREM.def.label;
pltData.dimord  = 'chan_time';
pltData.time    = 0;
pltData.avg     = squeeze(outREM.rhoval);

% Highlight selected channels
tfg.highlightchannel = outREM.def.label(outREM.mask);

% Plot the topoplot
ft_topoplotER(tfg, pltData);

% Set colormap and colorbar
colormap(gca, hvn_cmap_coolwarm);
cbar = colorbar;  % Create the colorbar and capture its handle

% Set 5 ticks evenly spaced along the colorbar
cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

% Format tick labels to one decimal place
cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

% Increase the font size of the colorbar tick labels
cbar.FontSize = 16;  % Adjust this value to your desired font size

% Add title
title('Correlation: theta mean change (E-N) and intrusion diary');

% Decrease figure size by 0.3 inches
figure_width_inch = 10 - 3; % Decreased width in inches
figure_height_inch = 8 - 3;  % Decreased height in inches

% Set figure size
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %% Theta correlation: Mean theta change and distress  
%============================================================================================%  load diary intrusion vals

%read intrusions
d_int=readtable('intr_mean_dis.csv');
d_int = d_int(:,[2:end]);


%convert to matrix
emo_id = table2array(d_int);

%General parameters
numSub  = 22;   % N
numCond = 2;    % Gruppen
numCh   = 63;   % channel
numBand = 2;    % frequency bands
numTime = 1;    % time window, i.e. 1st cycle, 2nd cycle and entire night and first 10 min

%conventional correlation       
    for n=1:63
        [rho(1,n),pval(1,n)] = corr(outREM.C1minC2int(:,n),emo_id, 'Type','Spearman', 'rows','complete');
    end

    A = find(pval<0.05)
    
    %scatter plots        
    figure
    scatter(outREM.C1minC2int(:,59),emo_id);
    lsline
    xlabel('theta change (e-n) pz', 'FontSize', 20)
    ylabel('Intrusion distress mean ', 'FontSize', 20)

    figure
    scatter(outREM.C1minC2int(:,32),emo_id);
    lsline
    xlabel('theta change (e-n) fc5', 'FontSize', 20)
    ylabel('Intrusion distress mean', 'FontSize', 20)
            
% statistical analyses fieldtrip
        sfg                     = [];
        sfg.channel             = outREM.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = -1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100;
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson       
        sfg.design = emo_id'; % hier 23 werte der emo 1 rein
        sfg.ivar = 1; % independent variable

tmpData = cell(1,22);
            for iSub = 1 : 22
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = outREM.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(outREM.C1minC2int(iSub,:));                                 
            end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
       
        %clear tmpStats    
%end         %% iBand


% plot theta intrusions
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 9;

for iBand = 1 %: numBand nur theta
    figure('Name',sprintf('%s power',outREM.def.band{iBand,2}));

    idx = 1;
   % for iTime = 1 %: numInt       
        %.. plot condition 1        
        pltData         = [];
        pltData.label   = outREM.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(out.rhoval); 
        tfg.highlightchannel    = outREM.def.label(out.mask);
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Correlation: Theta mean change (E-N) and intrusion distress (mean)')
       

end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %% Theta correlation: Mean theta change and agitated  
%==============================================================================%  load diary intrusion vals

%read intrusions
d_int=readtable('intr_mean_aufwuehl.csv');
d_int = d_int(:,[2:end]);


%convert to matrix
emo_id = table2array(d_int);

%General parameters
numSub  = 22;   % N
numCond = 2;    % Gruppen
numCh   = 63;   % channel
numBand = 2;    % frequency bands
numTime = 1;    % time window, i.e. 1st cycle, 2nd cycle and entire night and first 10 min

%conventional correlation       
    for n=1:63
        [rho(1,n),pval(1,n)] = corr(outREM.C1minC2int(:,n),emo_id, 'Type','Spearman', 'rows','complete');
    end

    A = find(pval<0.05)
    
    %scatter plots        
    figure
    scatter(outREM.C1minC2int(:,59),emo_id);
    lsline
    xlabel('theta change (e-n) pz', 'FontSize', 20)
    ylabel('Intrusion aufw mean ', 'FontSize', 20)

    figure
    scatter(outREM.C1minC2int(:,32),emo_id);
    lsline
    xlabel('theta change (e-n) fc5', 'FontSize', 20)
    ylabel('Intrusion ufw mean', 'FontSize', 20)
            
% statistical analyses fieldtrip
        sfg                     = [];
        sfg.channel             = outREM.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = -1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 100;
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson       
        sfg.design = emo_id'; % hier 23 werte der emo 1 rein
        sfg.ivar = 1; % independent variable

tmpData = cell(1,22);
            for iSub = 1 : 22
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = outREM.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(outREM.C1minC2int(iSub,:));                                 
            end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        out.rhoval = tmpStats.rho;
        out.pval = tmpStats.prob;
        out.mask = tmpStats.mask;
       
        %clear tmpStats    
%end         %% iBand


% plot theta intrusions
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 9;

for iBand = 1 %: numBand nur theta
    figure('Name',sprintf('%s power',outREM.def.band{iBand,2}));

    idx = 1;
   % for iTime = 1 %: numInt       
        %.. plot condition 1        
        pltData         = [];
        pltData.label   = outREM.def.label;
        pltData.dimord  = 'chan_time';
        pltData.time    = 0;
        pltData.avg     = squeeze(out.rhoval); 
        tfg.highlightchannel    = outREM.def.label(out.mask);
        ft_topoplotER(tfg,pltData);
        colormap(gca,hvn_cmap_coolwarm);
        colorbar
        title('Correlation: Theta mean change (E-N) and intrusion distress (mean)')
       

end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %% Theta correlation: Mean theta change and Panas pre to post IPT (post-pre)
%============================================================================================%  load diary intrusion vals

%read neg affect
d_int=readtable('panas_ipt_fu.csv');
d_int = d_int(:,[2:end]);


%convert to matrix
emo_id = table2array(d_int);

%General parameters
numSub  = 22;   % N
numCond = 2;    % Gruppen
numCh   = 63;   % channel
numBand = 2;    % frequency bands
numTime = 1;    % time window, i.e. 1st cycle, 2nd cycle and entire night and first 10 min

% %conventional correlation       
%     for n=1:63
%         [rho(1,n),pval(1,n)] = corr(outREM.C1minC2int(:,n),emo_id, 'Type','Spearman', 'rows','complete');
%     end
% 
%     A = find(pval<0.05)
    
%     %scatter plots        
%   figure
%         scatter(outREM.C1minC2int(:,5),emo_id,100,'filled');
%         lsline
%         xlabel('Theta change AFz', 'FontSize', 28)
%         ylabel('Negative affect (PANAS) IPT', 'FontSize', 28)
% 
% 
%     figure
%     scatter(outREM.C1minC2int(:,22),emo_id);
%     lsline
%     xlabel('theta change (e-n) ', 'FontSize', 20)
%     ylabel('panas ipt (post-pre)', 'FontSize', 20)
            
% statistical analyses fieldtrip
        sfg                     = [];
        sfg.channel             = outREM.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = -1;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 500;
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson       
        sfg.design = emo_id'; % hier 23 werte der emo 1 rein
        sfg.ivar = 1; % independent variable

tmpData = cell(1,22);
            for iSub = 1 : 22
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = outREM.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(outREM.C1minC2int(iSub,:));                                 
            end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        outREM.rhoval = tmpStats.rho;
        outREM.pval = tmpStats.prob;
        outREM.mask = tmpStats.mask;
       
        %clear tmpStats    
%end         %% iBand
    %% plot results
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 30;  % Increase highlight size for better visibility

% Create figure
figure('Name',sprintf('%s power'));

% Prepare data
pltData         = [];
pltData.label   = outREM.def.label;
pltData.dimord  = 'chan_time';
pltData.time    = 0;
pltData.avg     = squeeze(outREM.rhoval);

% Highlight selected channels
tfg.highlightchannel = outREM.def.label(outREM.mask);

% Plot the topoplot
ft_topoplotER(tfg, pltData);

% Set colormap and colorbar
colormap(gca, hvn_cmap_coolwarm);
cbar = colorbar;  % Create the colorbar and capture its handle

% Set 5 ticks evenly spaced along the colorbar
cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

% Format tick labels to one decimal place
cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

% Increase the font size of the colorbar tick labels
cbar.FontSize = 16;  % Adjust this value to your desired font size

% Add title
title('Correlation: theta mean change (E-N) and negative affect');

% Decrease figure size by 0.3 inches
figure_width_inch = 10 - 3; % Decreased width in inches
figure_height_inch = 8 - 3;  % Decreased height in inches

% Set figure size
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);
    %% Correlation between intrusion & HR

% load hr 7-9 vals 
        hr=readtable('hr_mean_7-9_spd.csv');
        hr = hr(:,[2:end])
        %convert to matrix
        hr = table2array(hr)

 % load diary intrusion vals 
            d_int=readtable('intrusion_diary_sum_spd.csv');
            d_int = d_int(:,[2:end]);
            
            
            %adapt intrusion file to hr file subjects
            d_int = d_int(2:6,8,10:22);
              
            %convert to matrix
            d_int = table2array(d_int);
                for n=1:63
                    [rho(1,n),pval(1,n)] = corr(outSWA.C1minC2slope(:,n),d_int, 'Type','Spearman', 'rows','complete');
                end

               A = find(pval<0.05)
%             
     %% corr2: theta and HR
        %% load hr vals 
        hr=readtable('hr_mean_7-9_spd.csv');
        hr = hr(:,[2:end])
        %convert to matrix
        hr = table2array(hr)
        
        %adapt spd file to hr file subjects
        outREM.C1minC2intr = outREM.C1minC2int([2:6,8,10:22],:)  
        %% correlation accounting for multiple comparisons with cluster statistics dens and hr change:
      
        numSub  = 19;
        
        sfg                     = [];
        sfg.channel             = outREM.def.label;
        sfg.parameter           = 'avg';
        sfg.statistic           = 'ft_statfun_correlationT'; %correlation instead of ttest
        sfg.method              = 'montecarlo';
        sfg.tail                = 0;  %einseitig                  % 0 = zweiseitig
        sfg.alpha               = 0.05;
        sfg.correctm            = 'cluster';
        sfg.numrandomization    = 1000; % number of permutations run
        sfg.neighbours          = inMont.neighbours;
        sfg.clusteralpha        = 0.05;
        sfg.clusterstatistic    = 'maxsum';
        sfg.correcttail         = 'alpha';
        sfg.minnbchan           = 1;
        sfg.type                = 'Spearman'; %Spearman Pearson
        
        sfg.design = hr'; % 
        sfg.ivar = 1; % independent variable


        tmpData = cell(1,19);
              for iSub = 1 : numSub
                tmpData{iSub}.time     = 0; 
                tmpData{iSub}.label    = outREM.def.label;
                tmpData{iSub}.dimord   = 'chan_time';
                tmpData{iSub}.avg      = squeeze(outREM.C1minC2intr(iSub,:));%
              end
    
        tmpStats = ft_timelockstatistics(sfg,tmpData{:});
    
        outREM.rhoval = tmpStats.rho;
        outREM.pval = tmpStats.prob;
        outREM.mask = tmpStats.mask;
        
        %clear tmpStats
        %% plot results
tfg                 = [];
tfg.layout          = inMont.lay;
tfg.comment         = 'no';
tfg.highlight       = 'on';
tfg.highlightsymbol = '.';
tfg.highlightcolor  = [1 1 0];
tfg.highlightsize   = 30;  % Increase highlight size for better visibility

% Create figure
figure('Name',sprintf('%s power'));

% Prepare data
pltData         = [];
pltData.label   = outREM.def.label;
pltData.dimord  = 'chan_time';
pltData.time    = 0;
pltData.avg     = squeeze(outREM.rhoval);

% Highlight selected channels
tfg.highlightchannel = outREM.def.label(outREM.mask);

% Plot the topoplot
ft_topoplotER(tfg, pltData);

% Set colormap and colorbar
colormap(gca, hvn_cmap_coolwarm);
cbar = colorbar;  % Create the colorbar and capture its handle

% Set 5 ticks evenly spaced along the colorbar
cbar.Ticks = linspace(cbar.Limits(1), cbar.Limits(2), 5);

% Format tick labels to one decimal place
cbar.TickLabels = arrayfun(@(x) sprintf('%.1f', x), cbar.Ticks, 'UniformOutput', false);

% Increase the font size of the colorbar tick labels
cbar.FontSize = 16;  % Adjust this value to your desired font size

% Add title
title('Correlation: theta mean change (E-N) and HR');

% Decrease figure size by 0.3 inches
figure_width_inch = 10 - 3; % Decreased width in inches
figure_height_inch = 8 - 3;  % Decreased height in inches

% Set figure size
set(gcf, 'Units', 'Inches', 'Position', [1, 1, figure_width_inch, figure_height_inch]);

%%REM segment analyses: 
% Extract number of REM segments for each condition
remSegCount_trauma  = squeeze(inPwr.dof(:,1,3));  % trauma = cond 1
remSegCount_neutral = squeeze(inPwr.dof(:,2,3));  % neutral = cond 2

% Paired t-test
[~, pval_dof, ~, stats_dof] = ttest(remSegCount_trauma, remSegCount_neutral);

% Output
fprintf('\nREM segment counts (entire night):\n');
fprintf('Trauma:  Mean = %.2f\n', mean(remSegCount_trauma));
fprintf('Neutral: Mean = %.2f\n', mean(remSegCount_neutral));
fprintf('t(%d) = %.2f, p = %.4f\n', stats_dof.df, stats_dof.tstat, pval_dof);


%% supplementary plot:
%% Boxplot-Panelplot 

% Pfade anpassen, falls nötig
load('spindle_data_for_plot.mat');     % enthält: Spindle_Data
load('sleep_param_swa.mat');          % enthält: SWA_Data
load('sleep_param_swa_slope.mat');    % enthält: SWA_Slope_Data
load('sleep_param_theta.mat');        % enthält: REM_Theta_Data

% Struktur erstellen mit echten Einzelwerten
data.SWA_Power          = SWA_Power_Data;             % [22 x 2]
data.SWA_Slope          = SWA_Slope_Data;       % [22 x 2]
data.Spindle_Count      = spindle_data.Spindle_Count;   % [22 x 2]
data.Spindle_Density    = spindle_data.Spindle_Density; % [22 x 2]
data.Spindle_Amplitude  = spindle_data.Spindle_Amplitude; % [22 x 2]
data.REM_Theta_Power    = REM_Theta_Data;       % [22 x 2]

% Achsentitel & Plotnamen
param_names = {
    'SWA Power', ...
    'SWA Slope', ...
    'Spindle Count', ...
    'Spindle Density', ...
    'Spindle Envelope', ...
    'REM Theta Power'};

y_labels = {
    'Power (\muV^2)', ...
    'Slope (\muV/unit)', ...
    'Count', ...
    'Density (spindles/min)', ...
    'Envelope (\muV)', ...
    'Power (\muV^2)'};

param_keys = fieldnames(data);
conds = {'Trauma', 'Neutral'};

% Plot erstellen
figure('Color','w','Position',[100 100 1200 600]);

for i = 1:6
    subplot(2,3,i)
    
    % Boxplot für Trauma & Neutral
    boxplot(data.(param_keys{i}), 'Labels', conds, ...
        'Colors','k','Symbol','k+','Widths',0.6)
    
    ylabel(y_labels{i}, 'FontSize', 10)
    title(param_names{i}, 'FontWeight', 'bold', 'FontSize', 11)
    set(gca, 'FontSize', 10)
    box off
end

sgtitle('Sleep Parameters by Experimental Condition', 'FontSize', 14, 'FontWeight', 'bold');


