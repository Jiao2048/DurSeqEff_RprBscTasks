% Name:     mdl_Probabilistic_choice.m
% Date:       Jan. 08, 2025
% Contact:  jiaowu2020@gmail.com
% adapted from: Li, B., Wang, B., & Zaidel, A. (2023). Modality-specific sensory and
% decisional carryover effects in duration perception. BMC biology, 21(1), 48.

% Probabilistic choice model
close all; clear; clc;

%% 1. one-back
T = readtable('../data/Exp1_dataJdg_all.csv');
% columns: curDur, RP, RT, normalized curDur, RP 
T.nmlCurDur = log(T.curDur)./rms(log(T.curDur));
T.nmlPreDur = log(T.preDur)./rms(log(T.preDur));
T.preRP(T.preBias<0) = 0; % categorize RJ by preBias is pos. or neg.
T.preRP(T.preBias>0) =  1;

% model fitting
% coef. outputs: general bias, curDur, preDur and preRP
data = T(:,{'nPar','nmlCurDur','RP','nmlPreDur','preRP'});
tbl_coefs_all = LogRegression(data, {'gnlBias','nmlCurDur','preDur','preRP'});
writetable(tbl_coefs_all, ['../stats/mdl_coefs_all_1back.csv']);

data_JJ = T(T.preTask==2,:);
data_JJ.nmlCurDur = log(data_JJ.curDur)./rms(log(data_JJ.curDur));
data_JJ.nmlPreDur = log(data_JJ.preDur)./rms(log(data_JJ.preDur));
data_lgr_JJ = data_JJ(:, {'nPar','nmlCurDur','RP','nmlPreDur'}); %  ,'preRP'
tbl_coefs_JJ = LogRegression(data_lgr_JJ, {'gnlBias','nmlCurDur','preDur'}); %   ,'preRP'
writetable(tbl_coefs_JJ, '../stats/mdl_coefs_JJ_1back.csv');

% preBias
data_RJ = T(T.preTask==1,:);
data_RJ.nmlCurDur = log(data_RJ.curDur)./rms(log(data_RJ.curDur));
data_RJ.nmlPreDur = log(data_RJ.preDur)./rms(log(data_RJ.preDur));
data_lgr_RJ = data_RJ(:, {'nPar','nmlCurDur','RP','nmlPreDur'}); % ,'preDevGrp'
tbl_coefs_RJ = LogRegression(data_lgr_RJ, {'gnlBias','nmlCurDur','preDur'}); % ,'preBias'
writetable(tbl_coefs_RJ, '../stats/mdl_coefs_RJ_1back.csv');

% preBias is pos. or neg.
data_lgr_RJ_preBiasGrp = data_RJ(:, {'nPar','nmlCurDur','RP','nmlPreDur','preRP'});
tbl_coefs_RJ_preBiasGrp = LogRegression(data_lgr_RJ_preBiasGrp, {'gnlBias','nmlCurDur','preDur','preRP'});
writetable(tbl_coefs_RJ_preBiasGrp, '../stats/mdl_coefs_RJ_1back_preBiasGrp.csv');

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % for JJ trials only
% % load data
% T = readtable('../data/Exp1_dataJdg_JJ.csv');
% % columns: curDur, RP, RT, normalized curDur, RP 
% data = T(:,{'nPar','curDur','RP','RT','preDur','preRP'});
% data.nmlCurDur = log(data.curDur)./rms(log(data.curDur));
% data.nmlPreDur = log(data.preDur)./rms(log(data.preDur));
% 
% % model fitting
% % coef. outputs: general bias, curDur, preDur and preRP
% parList = unique(data.nPar);
% nPar = length(parList);
% coefs = zeros(nPar, 4);
% for i = 1:nPar
%     ipar = parList(i);
%     tmp = data(data.nPar==ipar,:);
%     [beta, dev, stats] = glmfit([tmp.nmlCurDur, tmp.nmlPreDur, tmp.preRP], tmp.RP, 'binomial','link','logit');
%     coefs(i,:) = beta;
% end
% 
% % plot estiamted coefficients
% % figure; hold on;
% % scatter(ones(nPar,1), coefs(:,3), 'filled', 'DisplayName', 'preDur');
% % scatter(ones(nPar,1), coefs(:,4), 'filled', 'DisplayName', 'preRpr');
% 
% % save stats
% tbl_coefs_JJ = array2table(coefs, 'VariableNames', {'gnlBias','nmlCurDur','preDur','preRP'});
% writetable(tbl_coefs_JJ, '../stats/mdl_coefs_JJ_1back.csv');
% 
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % for RJ trials only
% % load data
% T = readtable('../data/Exp1_dataJdg_RJ.csv');
% % columns: curDur, RP, RT, normalized curDur, RP 
% data = T(:,{'nPar','curDur','RP','RT','preDur','preRpr','preBias'});
% data.nmlCurDur = log(data.curDur)./rms(log(data.curDur));
% data.nmlPreDur = log(data.preDur)./rms(log(data.preDur));
% data.nmlPreRpr = log(data.preRpr)./rms(log(data.preRpr));
% 
% % model fitting
% % coef. outputs: general bias, curDur, preDur and preRP
% parList = unique(data.nPar);
% nPar = length(parList);
% coefs1 = zeros(nPar, 4);
% coefs2 = zeros(nPar, 4);
% for i = 1:nPar
%     ipar = parList(i);
%     tmp = data(data.nPar==ipar,:);
%     [beta1, dev, stats] = glmfit([tmp.nmlCurDur, tmp.nmlPreDur, tmp.preRpr], tmp.RP, 'binomial','link','logit');
%     [beta2, dev, stats] = glmfit([tmp.nmlCurDur, tmp.nmlPreDur, tmp.preBias], tmp.RP, 'binomial','link','logit');
%     coefs1(i,:) = beta1;
%     coefs2(i,:) = beta2;
% end
% 
% % plot estiamted coefficients
% % figure; hold on;
% % scatter(ones(nPar,1), coefs1(:,3), 'filled', 'DisplayName', 'preDur');
% % scatter(ones(nPar,1)+1, coefs1(:,4), 'filled', 'DisplayName', 'preRpr');
% 
% % save stats
% tbl_coefs_RJ_preRpr = array2table(coefs1, 'VariableNames', {'gnlBias','nmlCurDur','preDur','preRpr'});
% writetable(tbl_coefs_RJ_preRpr, '../stats/mdl_coefs_RJ_1back_preRpr.csv');
% 
% tbl_coefs_RJ_preBias = array2table(coefs2, 'VariableNames', {'gnlBias','nmlCurDur','preDur','preBias'});
% writetable(tbl_coefs_RJ_preBias, '../stats/mdl_coefs_RJ_1back.csv');

%% 2. 2- to n-back trials
% load data
data_ori = readtable('../data/data_exp1.csv');
data_ori.nmlCurDur = log(data_ori.curDur)./rms(log(data_ori.curDur));

para.nTinB = 32;
para.nB = 20;
parList = unique(data_ori.nPar);
nPar = length(parList);

% prepare data
nback_data = data_ori(:, {'nPar','curTask','nmlCurDur','RP','durBias','rprDur', 'preDur', 'preRP', 'preBias'});
for iback = 2:10 % previous n-2 to n-10 trial
    crrFlg_tmp = repmat([false(iback,1); true(para.nTinB-iback,1)], para.nB*nPar, 1);
    preFlg_tmp = repmat([true(para.nTinB-iback,1); false(iback,1)], para.nB*nPar, 1);
    preList = {'preTask', 'preDur', 'preRP', 'preBias', 'preRpr'};
    curList = {'curTask', 'nmlCurDur', 'RP', 'durBias', 'rprDur'};
    for iPara = 1:length(preList)
        nback_data.tmp(crrFlg_tmp) = nback_data.(curList{iPara})(preFlg_tmp);
        nback_data.Properties.VariableNames{end} = [preList{iPara}, num2str(iback), 'back'];
    end
end

nback_data_valid = nback_data(nback_data.RP>0,:);
nback_data_valid.RP = nback_data_valid.RP - 1;

% model fitting for n-back trials
for iback = 2:10
    % set parameters for fitting
    col_preTask = ['preTask', num2str(iback), 'back'];
    colList_preDur = ['preDur', num2str(iback), 'back'];
    colList_preRP = ['preRP', num2str(iback), 'back'];
    colList_preBias = ['preBias', num2str(iback), 'back'];
    varName_coef_JJ = [{'gnlBias','nmlCurDur'}, colList_preDur, colList_preRP];
    varName_coef_RJ = [{'gnlBias','nmlCurDur'}, colList_preDur, colList_preBias];
    
    % prepare data for fitting
    nback_data_JJ = nback_data_valid(nback_data_valid.(col_preTask)==2, [{'nPar','nmlCurDur','RP'}, colList_preDur, colList_preRP]);
    nback_data_RJ = nback_data_valid(nback_data_valid.(col_preTask)==1, [{'nPar','nmlCurDur','RP'}, colList_preDur, colList_preBias]);
    
    % coef. outputs: general bias, curDur, RP, preDur or preRP
    tbl_coefs_JJ = LogRegression(nback_data_JJ, varName_coef_JJ);
    writetable(tbl_coefs_JJ, ['../stats/mdl_coefs_JJ_', num2str(iback),'back.csv']);
    
    tbl_coefs_RJ = LogRegression(nback_data_RJ, varName_coef_RJ);
    writetable(tbl_coefs_RJ, ['../stats/mdl_coefs_RJ_', num2str(iback),'back.csv']);
    
end

%%
function tbl_coefs = LogRegression(data4lgr, varName)
parList = unique(data4lgr.nPar);
nPar = length(parList);
coefNo = length(varName);
coefs = zeros(nPar, coefNo);
for i = 1:nPar
    ipar = parList(i);
    tmp = data4lgr(data4lgr.nPar==ipar,:);
    data4fit = table2array(tmp(:, [2, 4:end])); % [tmp.nmlCurDur, tmp.preDur, tmp.preRP, tmp.preDur2back, tmp.preRP2back];
    [beta, dev, stats] = glmfit(data4fit, tmp.RP, 'binomial','link','logit');
    coefs(i,:) = beta';
end
tbl_coefs = array2table(coefs, 'VariableNames', varName);
end






