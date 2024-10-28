% Date: Jul 16, 2024
% Contact: jiaowu2020@gmail.com

function v2_main()

try
    close all;
    Screen('CloseAll');
    clear;
    clc;
    Screen('Preference', 'SkipSyncTests', 1);
    
    %%%%%%%%%%%%%%%%%%
    % parameters for program control
    isDebug = 1; % 1-debug mode, 0-normal mode
    isFullScreen = 1; % 1- full screen, 0-not full screen
    isPracRpr = 0;
    isPracWhole = 1;
    withFeedback = 0;
    
    %% exp design matrix
    %%%%%%%%%%%%%%%%%%
    % parameters for design
    durLevel = 8;
    oriLevel = 10;
    nTrlsBlk = 32;
    nBlk = 20;
    nSes = 1;
    allDurs = [500, 610, 740, 910, 1100, 1340, 1640, 2000]/1000;
    stdDur = round(geomean(allDurs),2);
    oris = [-81, -63, -45, -27, -9, 9, 27, 45, 63, 81]; % vertical = 0 degree
    oriRef = [-22.5, -13.5, -4.5, 4.5, 13.5, 22.5]; % relative to target orientation
    
    % get condition parameters from prompt
    exp = CExp(4, durLevel, 'blockFactor', 2, 'blockRepetition', 4);
    exp.subInfo(); % acquire subject information
    if(strcmp(exp.sName, 'cancelled'))
        disp('This experiment has been cancelled!')
        return;
    end
    
    %%%%%%%%%%%%%%%
    % generate condition matrix
    % Design pilot 1: (10 level x 4 repeats) x (2 type x 4 repeats) blocks x 2 sessions = 640 trials
    % Design pilot 2: (8 level x 2 tasks x 2 repeats) x 20 blocks = 640 trials
    % col 1 - duration level (8 levels)
    % col 2 - task distribution (1)
    % col 3 - task (duration reproduction=1, duration discrimination=2)
    % col 4 - orientation level  (10 levels);
    % col 5 - nT;
    % col 6 - nBlk;
    % col 7 - sessionType (1);
    %%%% duration session
    exp1 = CExp(2, [durLevel 2], 'blockFactor', 1, 'blockRepetition', nBlk);
    exp1.seq(:,[2 3]) = exp1.seq(:,[3 2]); % swap two columns
    % randomized orientations
    tmp_ori = [];
    for i = 1:64
        tmp_ori = [tmp_ori; randperm(oriLevel)'];
    end
    tmp_ori_seq = reshape(tmp_ori, [], 2);
    exp1.seq(exp1.seq(:,3)==1,4) = tmp_ori_seq(:,1);
    exp1.seq(exp1.seq(:,3)==2,4) = tmp_ori_seq(:,2);
    exp1.seq(:,5) = repmat((1:nTrlsBlk)', nBlk, 1); % nT in block
    exp1.seq(:,6) = reshape(repmat(1:nBlk, nTrlsBlk,1), [],1); % nBlk
    exp1.seq(:,7) = 1; % 1-dur task, 2-ori task
    exp.seq = exp1.seq;
    exp.maxTrls = size(exp.seq,1);
    
    
    %%%%%%%%%%%%%%%%%%
    % parameters for visual display
    para.black = [0 0 0];
    para.grey = [128, 128, 128];
    para.orange = [237 125 49]; % 140.*[1, 0.647, 0.244]; % [0, 134, 0]; % need to be adjust for different monitor
    para.blue = [68 114 196]; % 149.*[0.244, 0.647, 1]; % [192, 0, 0];
    para.green = [0, 134, 0]; % color of feedback dot
    para.red = [192, 0, 0]; % color of feedback dot
    para.bgColor = [128, 128, 128]; % [0 0 0]; % [128, 128, 128]; %  background color
    para.fgColor = 255; % foreground color
    para.itemSize = 8*(100/150);
    para.dotSize = 1.5*(100/150);
    para.pmptSize = 15*(100/150);
    para.refLineW = 0.15*(100/150); % line weight
    para.refLineS = 22.5*(100/150); % line size
    vdispPos = [0 0]; % [-5, 0; 5, 0]; % atan(12/57)*180/pi()
    para.crssSize = 20; % size of fixation
    para.fbRange = [-100, -0.3; -0.3, -0.05; -0.05, 0.05; 0.05, 0.3; 0.3, 100];
    para.fbDotSize = 100/150;
    para.xyFeedbackArray = [-2,0; -1, 0; 0, 0; 1, 0; 2,  0] * 1.5;
    para.instrRect = [1.56 1].*23;
    
    %%%%%%%%%%%%%%%%%%
    % screen object
    v = CDisplay('bgColor',para.bgColor, 'fontSize', 20, 'lineSpace', 2,...
        'monitorSize', 18, 'fullWindow', isFullScreen, 'skipSync',1);
    infoText = init_text;
    HideCursor;
    if isDebug == 1
        ShowCursor;
    end
    
    %%%%%%%%%
    % stimuli
    vGabor = v.createGabor(1, 1);
    
    % cue
    vBlueDot = v.createShape('circle', para.dotSize, para.dotSize,'fill', 1, 'color', para.blue);
    jdgPmpt = imread('img/Pmpt_TimeJdg.png');
    vJdgPmpt = Screen('MakeTexture', v.wnd, jdgPmpt);
    
    % feedback
    feedback_crr = imread('img/correct.png');
    feedback_inc = imread('img/incorrect.png');
    vFbCrr = Screen('MakeTexture', v.wnd, feedback_crr);
    vFbInc = Screen('MakeTexture', v.wnd, feedback_inc);
    feedback_short = imread('img/tooshort.png');
    feedback_good = imread('img/welldone.png');
    feedback_long = imread('img/toolong.png');
    vFbshort = Screen('MakeTexture', v.wnd, feedback_short);
    vFbgood = Screen('MakeTexture', v.wnd, feedback_good);
    vFblong = Screen('MakeTexture', v.wnd, feedback_long);
    
    % instruction
    durInstr2 = imread('img/Instr_Dur2.png');
    vDurInstr2 = Screen('MakeTexture', v.wnd, durInstr2);
    
    % keyboard settings
    KbName('UnifyKeyNames');
    psKb = CInput('k', 6, {'DownArrow'}); % for the program flow
    rpKb = CInput('k', [1 2], {'LeftArrow','RightArrow'}); % discrimination task
    rpMs = CInput('m', [1 2]); % reproduction task
    
    %%%%%%%%%%% start of a trial
    for trialID = 1:exp.maxTrls
        % exp.seq columns:
        % Design pilot 2: (8 level x 2 tasks x 2 repeats) x 20 blocks = 640 trials
        % col 1 - duration level (8 levels)
        % col 2 - task distribution (1)
        % col 3 - task (duration reproduction=1, duration discrimination=2)
        % col 4 - orientation level  (10 levels);
        % col 5 - nT;
        % col 6 - nBlk;
        % col 7 - sessionType (1);
        cond = exp.getCondition; % get condition array from exp configuration
        sesType = cond(7);
        iTask = cond(3); % current task
        iBlk = cond(6); % current block index
        iTrlBlk = cond(5); % current trial index in each block
        curDur = allDurs(cond(1));
        curOri = oris(cond(4));
        curStdDur = stdDur; % stdDur(3-cond(2));
        
        % Judgement task answers
        if ismember(cond(1), [1 2 3 4])
            dur_dsc_ans = 1; % target is the short one
        elseif ismember(cond(1), [5 6 7 8])
            dur_dsc_ans = 2; % target is the long one
        end
        
        %%%%%%%%%%% instructions
        if iTrlBlk == 1 % instruction at the start of each block
            % start of each session
            if iBlk == 1
                v.dispItems(vdispPos, vDurInstr2, para.instrRect);
                psKb.wait; % wait for DOWN ARROW key
            elseif iBlk == (nBlk/2)+1 % long break
                v.dispText('Long Break');
                WaitSecs(60);
                v.dispText('Long Break \n\n Please press DOWNARROW key to continue.');
                psKb.wait;
            end
            
            %%%%%%%%%% formal practice
            if ismember(iBlk, [1, nBlk+1])
                if isPracWhole == 1
                    WaitSecs(0.2);
                    v.dispText('Practice \n\n Please press DOWN ARROW key to start.');
                    psKb.wait;
                    % parameters
                    para.allDurs = allDurs;
                    para.oris = oris;
                    para.stdDur = stdDur;
                    para.vGabor = vGabor;
                    para.vdispPos = vdispPos;
                    para.vBlueDot = vBlueDot;
                    para.vJdgPmpt = vJdgPmpt;
                    para.vFbCrr = vFbCrr;
                    para.vFbInc = vFbInc;
                    para.vFbshort = vFbshort;
                    para.vFbgood = vFbgood;
                    para.vFblong = vFblong;
                    
                    % start practice
                    prac_whole(v, rpMs, rpKb, exp, para, sesType, infoText);
                    
                    if rpMs.wantStop || rpKb.wantStop
                        v.dispText('Stop in runing practice...');
                        psKb.wait;
                        break;
                    end
                    
                    v.dispText('Practice is finished. \n\n Please press DOWN ARROW key to continue.');
                    psKb.wait;
                    WaitSecs(0.5);
                end
            end
            
            %%%%%%%%%% time reproduction practice
            if ismember(iBlk, [1, nBlk+1])
                if isPracRpr == 1
                    WaitSecs(0.2);
                    v.dispText('Duration Reproduction Warm Up \n\n Please press DOWN ARROW key to start.');
                    psKb.wait;
                    
                    prac_reproduction(v, rpMs, exp, para, vGabor, vBlueDot);
                    
                    if rpMs.wantStop || rpKb.wantStop
                        v.dispText('Stop in runing practice...');
                        psKb.wait;
                        break;
                    end
                    
                    v.dispText('Duration Reproduction Warm Up is finished. \n\n Please press DOWN ARROW key to continue.');
                    psKb.wait;
                    WaitSecs(0.5);
                end
            end
            
            % start of a block
            v.dispText(['Block ', num2str(iBlk) '/' num2str(nBlk*2), '\n\n ', ...
                '\n\n Please press DOWNARROW key to start this block.']);
            psKb.wait;
            
            % present standard duration before start of the block
            if sesType == 1 && iTrlBlk == 1
                v.dispText('The standard duration for judgement task in this block will present 5 times. \n\n Plesae pay attention.')
                WaitSecs(1);
                v.dispText(' ');
                WaitSecs(0.5);
                
                randOriStim = oris(randi(10, 5, 1)); % randomized orientation
                for i = 1:5
                    v.dispGabor(vGabor, randOriStim(i));
                    WaitSecs(curStdDur - 0.04);
                    v.dispText(' ');
                    WaitSecs(0.5);
                end
                WaitSecs(0.5);
                v.dispText('The formal task starts now. Please get ready.')
                WaitSecs(1);
            end
        end
        
        %%%%%%%%%%%%%%%%%%%%%%%%%%
        % 1. Display fixation
        v.dispFixation(para.crssSize);
        WaitSecs(0.5); % wait 500 ms
        
        %%%%%%%%%%%%%%%%%%%%%%%%%%
        % 2. Display stimulus
        v.dispGabor(vGabor, curOri);
        vInitTime_stim1 = GetSecs;
        WaitSecs(curDur - 0.04);
        v.dispText(' ');
        phyDuration = GetSecs - vInitTime_stim1;
        WaitSecs(0.3);
        
        %%%%%%%%%%%%%%%%%%%%%
        % 3. Response (according to task)
        % cue - response - feedback (optional)
        if iTask == 1 % duration reproduction task
            % response sign
            v.dispItems(vdispPos, vBlueDot, [para.dotSize, para.dotSize]);
            vInitTime_RP = GetSecs; % the onset of Response Time
            [n_Key, keyInitTime] = rpMs.response; % Detect response (press)
            v.dispGabor(vGabor, curOri);
            vInitTime_Rpr = GetSecs;
            mouseReleaseTime = rpMs.keyRelease; % Detect resposne (release)
            [vbl, vStopTime] =  Screen('Flip', v.wnd);
            % record response indicators
            rprDur = mouseReleaseTime - keyInitTime; % mouse reproduction
            phyRpr = vStopTime - vInitTime_Rpr;
            RT = keyInitTime - vInitTime_RP;
            
            delta = (rprDur - curDur)/curDur;
            cIdx = para.fbRange > delta;
            idx = find(xor(cIdx(:,1),cIdx(:,2)));
            if withFeedback == 1 % Display feedback
                if idx == 1
                    v.dispItems(vdispPos, vFbshort, [para.pmptSize, para.pmptSize]);
                    crr = 0;
                elseif idx == 5
                    v.dispItems(vdispPos, vFblong, [para.pmptSize, para.pmptSize]);
                    crr = 0;
                elseif ismember(idx, [2 3 4])
                    v.dispItems(vdispPos, vFbgood, [para.pmptSize, para.pmptSize]);
                    crr = 1;
                end
                WaitSecs(0.5);
            end
            curRefOri = 0;
            
        elseif iTask == 2 % duration discrimination
            timeTh = 5; % maximum RT of 5 sec
            n_Key = -1;
            % Display sign
            v.dispItems(vdispPos, vJdgPmpt, [para.pmptSize, para.pmptSize]);
            
            % record response
            t_disp = GetSecs();
            t_keyPress =  t_disp;
            t_Th = GetSecs();
            while(1)
                [n_Key,  t_keyPress] = rpKb.response(0);  
                if n_Key > 0
                    break;
                end
                if ((t_Th - t_disp) >  timeTh)
                    break
                end
                t_Th = GetSecs();
            end
            Screen('Flip', v.wnd);
            if n_Key < 0
                crr = -1; % miss
            elseif (n_Key) == dur_dsc_ans || dur_dsc_ans == 3
                crr = 1; % correct
                if withFeedback == 1
                    v.dispItems(vdispPos, vFbCrr, [para.pmptSize, para.pmptSize]);
                end
            elseif (n_Key) == 3 - dur_dsc_ans
                crr = 0;
                if  withFeedback == 1
                    v.dispItems(vdispPos, vFbInc, [para.pmptSize, para.pmptSize]);
                end
            end
            RT = t_keyPress - t_disp;
            curRefOri = 0;
        end
        
        if rpMs.wantStop || rpKb.wantStop
            v.dispText(infoText.stopInfo);
            disp(infoText.stopInfo);
            break;
        end
        
        %%%%%%%%%%%%%%%%%%%%%
        % 4. ITI (500~1000ms)
        WaitSecs(0.5+rand(1)/2);
        
        % save responses
        % response: tgtDur, phyDuration, rprDur, phyRpr, RT, n_Key, crr
        if iTask >= 2
            rprDur = 0;
            phyRpr = 0;
        end
        exp.setResp([curDur, phyDuration, rprDur, phyRpr, curOri, curRefOri, RT, n_Key, crr]);
        disp([curDur, rprDur, rprDur-curDur, n_Key, RT, crr]);
        
    end
    
    % closing the experiment
    exp.saveData;   %save data
    
    if rpMs.wantStop || rpKb.wantStop
        v.dispText(infoText.stopInfo);
        disp(infoText.stopInfo);
        v.close;
        Screen('CloseAll');
        return;
    end
    
    v.dispText(infoText.thankyou);
    WaitSecs(1);
    psKb.wait;
    ShowCursor;
    v.close;
    Screen('CloseAll');
    
catch ME
    disp(ME.message);
    disp(ME.stack);
    for iTrl=1:length(ME.stack)
        disp(ME.stack(iTrl).name);
        disp(ME.stack(iTrl).line);
    end
    v.close;
    Screen('CloseAll');
end % end try/catch
end % end whole colorworkingmemoryscript


function infoText = init_text
infoText.instruction = ['Instruction (session 1)\n\n ', ...
    'In this session, you are going to\n\n'...
    '- repeat (reproduce) durations by holding the left MOUSE BUTTON the same duration, and\n\n'...
    '- judge whether the durations is shorter or longer than the mean duration by pressing the left or right ARROW key.' ...
    '. \n\n']; 
infoText.startblock = 'Please press DOWN ARROW key to start.';
infoText.question = '?';
infoText.stopInfo = 'Stop in runing experiment...';
infoText.thankyou = 'The experiment is finished! \n Thank you very much!';
infoText.redTarget = ['<-'];
infoText.greenTarget = ['->'];
infoText.reproduction = ['|\nV'];
infoText.respLonger = ['Which is longer?\n\n'...
    '<--                       -->'];
infoText.instructionS1 = ['Instruction\n\n ', ...
    'In this session, you will first see two circles presented on the left and right side of the screen for different durations. '...
    '\n Then, a dot cue will show on either the left or the right side. '...
    '\n Your task is to reproduce the duration of the circle previously appeared on that side '...
    'as long as you perceive it was presented, by holding a MOUSE BUTTON the same duration. \n\n'];
infoText.instructionS2 = ['Instruction\n\n ', ...
    'In this session, you will first see two circles presented on the left and right side of the screen for different durations. '...
    '\n Then, a dot cue will show on either the left or the right side. '...
    '\n Your first task is to reproduce the duration of the circle previously appeared on that side '...
    '\n\n Then comes the second task, that is, to respond which circle presented LONGER by pressing LEFT or RIGHT ARROW key.\n\n'];
end


function prac_reproduction(v, rpMs, exp, para, vGabor, vBlueDot)

kb = CInput('k', [6 7 8], {'DownArrow', 'y', 'n'}); % for the program flow

v.dispText(['Instruction'...
    '\n\n Please keep in mind the duration that the gabor presented ' ...
    'and reproduce it by holding the left MOUSE BUTTON the same duration.' ...
    '\n\n The aim of this practice is to get an accurate reproduction of durations. ' ...
    'Please reproduce as accurately as possible.' ...
    '\n\n Please press DOWNARROW key to start practice.']);
kb.wait;

pracData = [];
iPracBlk = 0;
isContinue = true;
while isContinue
    iPracBlk = iPracBlk+1;
    % generate practice trials
    pracDurLvls = [500, 610, 740, 910, 1100, 1340, 1640, 2000]/1000; % 8 levels
    pracOriLvls = [-81, -63, -45, -27, -9, 9, 27, 45, 63, 81]; % 10 levels
    pracRepeat = 3; % each level repeats 3 times
    pracNT = size(pracDurLvls, 2)*pracRepeat;
    pracStim = repmat(pracDurLvls', [pracRepeat,1]);
    pracStim = pracStim(randperm(pracNT)); % randomize the stimuli
    pracOriStim = pracOriLvls(randi(10, pracNT, 1)); % randomized orientation
    
    pracMat = [];
    for iPrac = 1:pracNT
        pracDur = pracStim(iPrac);
        pracOri = pracOriStim(iPrac);
        % fixation
        v.dispFixation(para.crssSize);
        WaitSecs(0.5);
        % encoding: display stimuli
        v.dispGabor(vGabor, pracOri);
        vInitTime_prac = GetSecs;
        WaitSecs(pracDur - 0.003);
        v.dispText(' ');
        pracPhyDur = GetSecs - vInitTime_prac;
        WaitSecs(0.3);
        % reproduction
        v.dispItems([0 0], vBlueDot, [para.dotSize, para.dotSize]);
        vInitTime_RP = GetSecs; % the onset of Response Time
        [n_Key, keyInitTime] = rpMs.response; % Detect response (press)
        v.dispGabor(vGabor, pracOri);
        vInitTime_Rpr = GetSecs;
        mouseReleaseTime = rpMs.keyRelease; % Detect resposne (release)
        [vbl, vStopTime] =  Screen('Flip', v.wnd);
        % record response indicators
        pracRpr = mouseReleaseTime - keyInitTime; % mouse reproduction
        pracPhyRpr = vStopTime - vInitTime_Rpr;
        pracRT = keyInitTime - vInitTime_RP;
        % feedback
        feedbackDisplay = para.vFullFrames;
        delta = (pracRpr - pracDur)/pracDur;
        cIdx = para.fbRange > delta;
        idx = find(xor(cIdx(:,1),cIdx(:,2)));
        feedbackDisplay(idx) = para.vFullDisks(idx(1));
        v.dispItems(para.xyFeedbackArray, feedbackDisplay, [1, 1]);
        WaitSecs(0.5);
        v.dispText(' ');
        
        % pracMat: curDur, curOri, phyDur, rprDur, phyRpr, pracRT, Crr, nB
        pracMat = [pracMat; pracDur, pracOri, pracPhyDur, pracRpr, pracPhyRpr, pracRT, double(abs(idx-3))<1.5, iPracBlk];
        
        if rpMs.wantStop
            break;
        end
    end
    
    WaitSecs(1);
    accuracy = 100*sum(pracMat(:,7))/pracNT;
    v.dispText(['Your accuracy is ' num2str(accuracy) '%. \n\n Do you need another block of practice (y/n)?']);
    [~, kc] = KbWait;
    if KbName(kc) == 'y'
        isContinue = true;
    elseif KbName(kc) == 'n'
        isContinue = false;
    else
        disp('-------invalid input-------');
    end
    
    KbWait;
    pracData = [pracData; pracMat];
    
    if rpMs.wantStop
        v.dispText('Stop in runing practice...');
        break;
    end
end
save(['..' filesep 'data' filesep 'prac' filesep exp.sName '_rpr'], 'pracData');
csvwrite(['..' filesep 'data', filesep 'prac' filesep, exp.sName, '_rpr', '.txt'], pracData);
end


function prac_whole(v, rpMs, rpKb, exp, para, sesType, infoText)
load(['seq' filesep 'pracSeq_v2.mat']);
seq = pracSeq;

% get parameters
allDurs = para.allDurs;
oris = para.oris;
stdDur = para.stdDur;
vGabor = para.vGabor;
vdispPos = para.vdispPos;
vBlueDot = para.vBlueDot;
vJdgPmpt = para.vJdgPmpt;
vFbCrr = para.vFbCrr;
vFbInc = para.vFbInc;
vFbshort = para.vFbshort;
vFbgood = para.vFbgood;
vFblong = para.vFblong;
psKb = CInput('k', 6, {'DownArrow'}); % for the program flow

pracMat = [];
for trialID = 1:length(seq)
    % exp.seq columns:
    % col 1 - duration level (8 levels)
    % col 2 - task distribution (1)
    % col 3 - task (duration reproduction=1, duration discrimination=2)
    % col 4 - orientation level  (10 levels);
    % col 5 - nT;
    % col 6 - nBlk;
    % col 7 - sessionType (1);
    cond = seq(trialID,:); % get condition array
    sesType = cond(7);
    iTask = cond(3); % current task
    % iBlk = cond(6); % current block index
    iTrlBlk = cond(5); % current trial index in each block
    curDur = allDurs(cond(1));
    curOri = oris(cond(4));
    curStdDur = stdDur;
    
    % Judgement task answers
    if ismember(cond(1), [1 2 3 4])
        dur_dsc_ans = 1; % target is the short one
    elseif ismember(cond(1), [5 6 7 8])
        dur_dsc_ans = 2; % target is the long one
    end
    
    % present standard duration before start of the block
    if sesType == 1 && iTrlBlk == 1
        v.dispText('The standard duration for judgement task in this block will present 5 times. \n\n Plesae pay attention.')
        v.dispText('The standard duration for judgement task in this block will present 5 times. \n\n Plesae pay attention.\n\n Please press DOWNARROW key if you are ready.')
        psKb.wait;
        
        WaitSecs(0.5);
        randOriStim = oris(randi(10, 5, 1)); % randomized orientation
        for i = 1:5
            v.dispGabor(vGabor, randOriStim(i));
            WaitSecs(curStdDur - 0.04);
            v.dispText(' ');
            WaitSecs(0.5);
        end
        WaitSecs(0.5);
        % Countdown
        v.dispText('The practice task starts now. Please get ready. \n\n 3')
        WaitSecs(1);
        v.dispText('The practice task starts now. Please get ready. \n\n 2')
        WaitSecs(1);
        v.dispText('The practice task starts now. Please get ready. \n\n 1')
        WaitSecs(1);
    end
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%
    % 1. Display fixation
    v.dispFixation(para.crssSize);
    WaitSecs(0.5); % wait 500 ms
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%
    % 2. Display stimulus
    v.dispGabor(vGabor, curOri);
    vInitTime_stim1 = GetSecs;
    WaitSecs(curDur - 0.04);
    v.dispText(' ');
    phyDuration = GetSecs - vInitTime_stim1;
    WaitSecs(0.3);
    
    %%%%%%%%%%%%%%%%%%%%%
    % 3. Response (according to task)
    % cue - response - feedback (optional)
    if iTask == 1 % duration reproduction task
        v.dispItems(vdispPos, vBlueDot, [para.dotSize, para.dotSize]);
        vInitTime_RP = GetSecs; % the onset of Response Time
        [n_Key, keyInitTime] = rpMs.response; % Detect response (press)
        v.dispGabor(vGabor, curOri);
        vInitTime_Rpr = GetSecs;
        mouseReleaseTime = rpMs.keyRelease; % Detect resposne (release)
        [vbl, vStopTime] =  Screen('Flip', v.wnd);
        % record response indicators
        rprDur = mouseReleaseTime - keyInitTime; % mouse reproduction
        phyRpr = vStopTime - vInitTime_Rpr;
        RT = keyInitTime - vInitTime_RP;
        
        delta = (rprDur - curDur)/curDur;
        cIdx = para.fbRange > delta;
        idx = find(xor(cIdx(:,1),cIdx(:,2)));
        if idx == 1
            v.dispItems(vdispPos, vFbshort, [para.pmptSize, para.pmptSize]);
            crr = 0;
        elseif idx == 5
            v.dispItems(vdispPos, vFblong, [para.pmptSize, para.pmptSize]);
            crr = 0;
        elseif ismember(idx, [2 3 4])
            v.dispItems(vdispPos, vFbgood, [para.pmptSize, para.pmptSize]);
            crr = 1;
        end
        WaitSecs(0.5);
        curRefOri = 0;
        
    elseif iTask == 2 % duration discrimination
        timeTh = 5; % maximum RT of 5 sec
        n_Key = -1;
        % Display sign
        v.dispItems(vdispPos, vJdgPmpt, [para.pmptSize, para.pmptSize]);
        
        % record response
        t_disp = GetSecs();
        t_keyPress =  t_disp;
        t_Th = GetSecs();
        while(1)
            [n_Key,  t_keyPress] = rpKb.response(0);
            if n_Key > 0
                break;
            end
            if ((t_Th - t_disp) >  timeTh)
                break
            end
            t_Th = GetSecs();
        end
        Screen('Flip', v.wnd);
        if n_Key < 0
            crr = -1; % miss
        elseif (n_Key) == dur_dsc_ans || dur_dsc_ans == 3
            crr = 1; % correct
            v.dispItems(vdispPos, vFbCrr, [para.pmptSize, para.pmptSize]);
        elseif (n_Key) == 3 - dur_dsc_ans
            crr = 0;
            v.dispItems(vdispPos, vFbInc, [para.pmptSize, para.pmptSize]);
        end
        RT = t_keyPress - t_disp;
        curRefOri = 0;
        
    elseif iTask == 3 % orientation discrimination
        timeTh = 5; % maximum RT of 5 sec
        n_Key = -1;
        % Display sign
        v.dispItems(vdispPos, vRefLine, [para.refLineW, para.refLineS], curRefOri);
        
        % record response
        t_disp = GetSecs();
        t_keyPress =  t_disp;
        t_Th = GetSecs();
        while(1)
            [n_Key,  t_keyPress] = rpKb.response(0);
            if n_Key > 0
                break;
            end
            if ((t_Th - t_disp) >  timeTh)
                break
            end
            t_Th = GetSecs();
        end
        Screen('Flip', v.wnd);
        if n_Key < 0
            crr = -1; % miss
        elseif (n_Key) == ori_dsc_ans
            crr = 1; % correct
            v.dispItems(vdispPos, vFbCrr, [para.pmptSize, para.pmptSize]);
        elseif (n_Key) == 3 - ori_dsc_ans
            crr = 0;
            v.dispItems(vdispPos, vFbInc, [para.pmptSize, para.pmptSize]);
        end
        RT = t_keyPress - t_disp;
        
    end
    
    if rpMs.wantStop || rpKb.wantStop
        v.dispText(infoText.stopInfo);
        disp(infoText.stopInfo);
        break;
    end
    
    %%%%%%%%%%%%%%%%%%%%%
    % 4. ITI (500~1000ms)
    WaitSecs(0.5+rand(1)/2);
    
    % save responses
    % response: tgtDur, phyDuration, rprDur, phyRpr, RT, n_Key, crr
    if iTask >=2
        rprDur = 0;
        phyRpr = 0;
    end
    pracMat = [pracMat; curDur, phyDuration, rprDur, phyRpr, curOri, curRefOri, RT, n_Key, crr];
    disp([curDur, rprDur, rprDur-curDur, n_Key, RT, crr]);
    
end
save(['..' filesep 'data' filesep 'prac' filesep exp.sName '_prac'], 'pracMat');
csvwrite(['..' filesep 'data', filesep 'prac' filesep, exp.sName, '_prac.txt'], pracMat);
end

