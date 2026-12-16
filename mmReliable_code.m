% ## The code to reproduce Figure 11 comes from the mmReliable repository published by Ish Jain (Ish Kumar Jain).
% Paper: Two Beams Are Better Than One: Towards Reliable and High Throughput mmWave Links (SIGCOMM 2021)
% Source: https://github.com/ucsdwcsng/mmReliable/blob/main/Simulation/sensitivity_to_phase_amplitude/plot2D_SNR_with_perbeam_phase_and_power.m
% Dependency setup only: use the original mmReliable lib folder.
fig11root = fileparts(mfilename('fullpath'));
if isfolder(fullfile(fig11root,'lib'))
    addpath(fullfile(fig11root,'lib'));
elseif isfolder(fullfile(fig11root,'mmReliable-main','lib'))
    addpath(fullfile(fig11root,'mmReliable-main','lib'));
elseif isempty(which('get_multibeam_weights'))
    error('Add the original mmReliable lib folder to the MATLAB path before running this script.');
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% plot2D_SNR_with_perbeam_phase_and_power.m
% Author: Ish Jain
% Date Created: Dec 1 2020
% Description: This script tests the sensitivity of the gains due to
% multi-beam when the per-beam amplitude and phases are inaccurately
% estimated. While multi-beam provides higher SNR by exploiting
% environmental reflections, it could degrade due to inherent noisiness in
% the estimation of important parameters.
% %-------------------
% Outcome: The sensitivity of SNR gain as the per-beam amplitude/phase is
% estimated incorrectly in a two-beam multi-beam setup. We see from the
% generated plot that even if per-beam phase and amplitude are not known
% accurately, multi-beam still provides SNR gain and is tolerant to these
% errors.
% %-------------------
% This simulation assumes that the Angles of Departure (AoD) of the
% constituent beams are known exactly in advance through beam training
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clearvars
close all
plot_flag = 0;

%% Parameters

% Ground truth channel parameters
h.AOD = [0, 30];  % degrees
h.mag = [0, -3];  % db values
h.phase = [0, 40];% degree
h.nPaths = length(h.mag); % number of sparse channel paths

h.magabs = db2mag(h.mag);
h.complex = h.magabs.*exp(1j*deg2rad(h.phase));
%---------------------------

% Parameter sweep for generating plot
beam.AmpdBlist = 0:-1:-20;
beam.Phaselist = -180:5:180;
SNR_multi = zeros(length(beam.AmpdBlist), length(beam.Phaselist));
SNR_single = zeros(length(beam.AmpdBlist), length(beam.Phaselist));
SNR_oracle = zeros(length(beam.AmpdBlist), length(beam.Phaselist));
%

%% Simulation
% Steps
% 1. Fix a 2-path channel
% 2. Assume 2-beams in a multi-beam
% 3. Vary the relative phase and relative amplitude of 2nd beam w.r.t.
% first beam and plot SNR for each of those values

% Loop on phase and amplitude of 2nd beam
for pid = 1:length(beam.Phaselist)
    for aid = 1:length(beam.AmpdBlist)
        beamAOD = h.AOD;
        beamAmplitude = [1,db2mag(beam.AmpdBlist(aid))];
        beamPhase = [0,beam.Phaselist(pid)];

        [wsingle,bs] = get_multibeam_weights(beamAOD(1),1,0,8,0);
        Bsingle = bs.B;
        [wmulti,bm ] = get_multibeam_weights(beamAOD,beamAmplitude,beamPhase,8,0);
        Bmulti=bm.B;
        theta=bm.theta;
        
        SNR_multi(aid,pid) = get_SNR_from_beam_and_channel(h, Bmulti, theta);
        SNR_single = get_SNR_from_beam_and_channel(h, Bsingle, theta);
        
    end
end

%% Plotting
ff=figure(113); clf
ccolor = jet(256);
newmap = [repmat(ccolor(1,:), 256,1); ccolor(1:200,:)];
colormap(newmap);

imagesc( beam.Phaselist,beam.AmpdBlist, SNR_multi-SNR_single); axis 'xy';
cc = colorbar;
set(cc,'Ylim',[-4 2]);
ylabel(cc,'SNR gain', 'fontsize', 15)
xlim([-180,180])
ylabel('Amplitude (dB)')
xlabel('Phase (deg)')
hold on;
linhan1 = xline(-h.phase(2),'LineWidth',2);
yline(h.mag(2),'LineWidth',2);
xticks(-160:40:160)
set(gca,'fontsize',14 )
set(ff,'Units','Inches');
pos = get(ff,'Position');
set(ff,'PaperPositionMode','Auto','PaperSize',[pos(3), pos(4)+5]);
set(gcf,'PaperUnits', 'inches', 'paperposition', [0 0 6 2]); % Use 6,4 or 6,3 or 6,5 judiciously depending on space in the paper (2fig/column or 1fig/column)

title(["SNR Gain with errors.", "Lines represent ideal phase and magnitude"])

if(plot_flag)
    saveas(gcf,fullfile('figures','plot2D_multibeam_SNR_with_perbeam_phase_and_power.png'))
end


%% ## new changes
% Use the sweep above. Rows are amplitudes and columns are phases.
phase = beam.Phaselist;
amplitude = beam.AmpdBlist;
snr = SNR_multi;
s1 = SNR_single;
gain = snr - s1;

% Find the best point on the tested grid.
[peak, idx] = max(gain(:));
[ai, phaseIndex] = ind2sub(size(gain), idx);
bestPhase = phase(phaseIndex);
bestAmp = amplitude(ai);

% Single antenna at the first array position, using the same channel.
[we, be] = get_multibeam_weights(h.AOD(1), 1, 0, 1, 0);
se = get_SNR_from_beam_and_channel(h, be.B, be.theta);
vals = [se; s1; snr(idx)];
N = numel(wsingle);
labels = ["Single antenna"; sprintf('%d-element single beam',N); ...
          sprintf('%d-element dual beam',N)];

% Keep new results separate from the original files.
out = fullfile(fileparts(mfilename('fullpath')), 'results');
if ~isfolder(out), mkdir(out); end

% Heatmap and equal-power comparison.
f = figure('Color','w','Position',[100 100 1050 410]);
tiledlayout(1,2);
nexttile;
imagesc(phase, amplitude, gain);
axis xy; colormap(turbo);
c = colorbar; c.Label.String = 'SNR gain over one beam (dB)';
hold on;
plot(bestPhase,bestAmp,'wp','MarkerFaceColor','k','MarkerSize',12);
xlabel('Second-beam phase (degrees)');
ylabel('Second-beam amplitude (dB)');
title(sprintf('Peak gain: %.2f dB',peak));

nexttile;
bar(vals); xticks(1:3); xticklabels(labels); xtickangle(18);
ylabel('Normalized received SNR (dB)');
title('Equal total transmit power'); grid on;
text((1:3)',vals,compose('%.2f',vals),'HorizontalAlignment','center', ...
    'VerticalAlignment','bottom');
exportgraphics(f,fullfile(out,'midterm_comparison.png'),'Resolution',220);

% Slice the gain matrix through the measured peak.
g = figure('Color','w','Position',[100 100 1000 380]);
tiledlayout(1,2);
nexttile;
plot(phase,gain(ai,:),'LineWidth',1.8);
yline(0,'--'); xline(bestPhase,':'); grid on;
xlabel('Second-beam phase (degrees)'); ylabel('SNR gain (dB)');
title(sprintf('Amplitude fixed at %g dB',bestAmp));

nexttile;
plot(amplitude,gain(:,phaseIndex),'LineWidth',1.8);
yline(0,'--'); xline(bestAmp,':'); grid on;
xlabel('Second-beam amplitude (dB)'); ylabel('SNR gain (dB)');
title(sprintf('Phase fixed at %g degrees',bestPhase));
exportgraphics(g,fullfile(out,'phase_amplitude_slices.png'),'Resolution',220);

% Save the calculated values.
T = table(labels,vals,vals-se,vals-s1,'VariableNames', ...
    {'Scheme','NormalizedSNR_dB','GainOverSingleAntenna_dB','GainOverSingleBeam_dB'});
disp(T);
fprintf('Peak gain: %.5f dB at %g degrees and %g dB\n',peak,bestPhase,bestAmp);
writetable(T,fullfile(out,'comparison_results.csv'));
save(fullfile(out,'midterm_results.mat'),'h','phase','amplitude','snr', ...
    'gain','se','s1','peak','ai','phaseIndex','bestPhase','bestAmp','T');