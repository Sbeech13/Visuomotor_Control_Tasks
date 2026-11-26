%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Spatiotemporal Adaptation 1 - Click Delay 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Set the parameters 
sca;
close all;
clear; 
Screen ('Preference', 'SkipSyncTests', 1); 
PsychDefaultSetup(2);
rng('shuffle');

% Obtain and choose screens % 
screens = Screen('Screens');
screenNumber = 0;
rect = []; 
white = WhiteIndex(screenNumber);
black = BlackIndex(screenNumber);
red = [1 0 0];
Screen('Preference', 'SkipSyncTests', 2);
[window, windowRect] = PsychImaging('OpenWindow', screenNumber, black, rect);
[xCenter, yCenter] = RectCenter(windowRect);
[screenXpixels, screenYpixels] = Screen('WindowSize', window);
ifi = Screen('GetFlipInterval', window);
hertz = FrameRate(window);
topPriorityLevel = MaxPriority(window);
Priority(topPriorityLevel);
Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
d = audioread('BloopShot.wav');


%  Set number of trials per block and reponse matrix 
RandLagGroup = [1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1];
numBlocks = 30;
numTrialsPerBlock = 1;   
respMat = nan(2, numTrialsPerBlock);
WholeScoreMat = [];
TrialMat = [];
LagSteps = 10;

% -----------------------------------------------------------------------
%                           WELCOME SCREEN
% -----------------------------------------------------------------------

Screen('Preference', 'TextRenderer', 0); % Needed in Admin mode %
Screen('TextSize', window, 35);
Screen('TextFont', window, 'Arial'); 
Screen('TextStyle', window, 0);

% Draw the welcome message to the screen % 
DrawFormattedText(window, ['Hello and welcome to this experiment.\n\n' ...
    'A dot will move across the screen, you must try to click it.\n\n'...
    'Try not to move the mouse. Following a successful hit the target will change colour.'],...
    'Center', 'Center', white);

% Draw a red border %
Screen('FrameRect', window, red, windowRect, 5);

% Flip to the screen % 
Screen('flip', window);

% Press any key to progress
KbStrokeWait;

%-----------------------------------------------------------------------
%                             BLOCK LOOP 
% -----------------------------------------------------------------------

block = 0; 

for Blocks = 1:numBlocks
    block = block + 1; 
    if Blocks == 1
        RandTrialClass =  RandLagGroup(:,1);
    end 

    if RandTrialClass == 1

        % Set circle movement and click delay 
        baseCirc = [0 0 70 70];
        Amplitude = screenXpixels * 0.47;
        frequency = 0.2;
        angFreq = 2 * pi * frequency;
        StartPhase = [1.7 11];
        
        % Set click delay in frames
        ClickDelay = 15;
    end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                           EXPERIMENTAL LOOP
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%  Set pre-block parameters
TotalShots = 0; 
TrialNumber = 0; 
NumberOfMisses = 0;
hits = 0; 
Accuracy = 0;
WelcomeScreenClicks = 0;
LagOn = false;
Ybase = [300, 350, 400, 450, 500, 550, 600, 650, 700, 750, 800, 900, 1000];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                           Click to start 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   
ShowCursor

   while WelcomeScreenClicks == 0

    % Text output of mouse position draw in the centre of the screen %
    Screen('TextSize', window, 50);
    DrawFormattedText(window, 'Click HERE to start','center', 'center', red);

    % Draw a red frame for the screen %
    Screen('FrameRect', window, red, windowRect, 5);

    % Sync and get timestamp %
    vbl = Screen('Flip', window);
    waitframes = 1;
    [x, y, buttons] = GetMouse(window);
    [WelcomeScreenClicks,x,y,whichButton] = GetClicks(window);

    end 
    
% Loop for numTrials
for trial = 1:numTrialsPerBlock

%  Pre trial parameter reset
inside = 0; 
TargetHit = 0;
buttons = [0 0 0];
TrialNumber = TrialNumber + 1;
Phase = StartPhase(randi(numel(StartPhase)));
time = 0;
Lag = 0;
rectColor = [];
isEven = rem(trial, 2);
YstartTarget = Ybase(randi(numel(Ybase)));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Trial loop 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

while TargetHit == 0

    if isEven == 0
        rectColor = [1 0 0];
    end 
    if isEven ~= 0
        rectColor = [0 0 1]; 
    end 

    % Confine mouse to centre screen 
    WaitSecs(0.005); 
    HideCursor

    % -------------------------------------------------------------------
    %                      SET TARGET MOTION 
    % -------------------------------------------------------------------

    % Position of the square on this frame
    xpos1 = Amplitude * sin(angFreq * time + Phase);    
    % This is the point we want our square to oscillate around % 
    SquareXpos = xCenter + xpos1;
    % Center the rectangle on the centre of the screen
    TargetCirc = CenterRectOnPointd(baseCirc, SquareXpos, YstartTarget);
 
    % -------------------------------------------------------------------
    %                      DRAW COMPONENTS TO SCREEN 
    % -------------------------------------------------------------------

    % Draw the target to the screen
    Screen('FillOval', window, rectColor, TargetCirc);

    % Draw a red border %
    Screen('FrameRect', window, red, windowRect, 5); 

    % Draw dot over the mouse % 
    Screen('DrawDots', window, [x y], 15, white, [], 2);

    SetMouse(960, y, window, [], 0);

    % Draw a space for the score frame % 
    Screen('FrameRect', window, red, [1600 0 1920 225], 5); 

%-------------------------------------------------------------------------
%                             SCOREBOARD
%-------------------------------------------------------------------------

    % Text Properties % 
    Screen('Preference', 'TextRenderer', 0); 
    Screen('TextSize', window, 20);
    Screen('TextFont', window, 'Arial'); 
    Screen('TextStyle', window, 0);
    
    % Score Headline % 
    DrawFormattedText(window, 'Scores:', 1620, 50, red); 

    % Trial Number String % 
    TrialString = ['Trial Number: ' num2str(TrialNumber)]; 
    DrawFormattedText(window, TrialString, 1620, 100, white);
    
    % Text total shots string % 
    TotalShotString = ['Number Of Shots: ' num2str(TotalShots)];
    DrawFormattedText(window, TotalShotString, 1620, 150, white);
    
    % Total Misses % 
    NumberOfMisses = TotalShots - hits; 

    % Number of misses string % 
    TotalMissesString = ['Number Of Misses:' num2str(NumberOfMisses)];
    DrawFormattedText(window, TotalMissesString, 1620, 200, white);

%-------------------------------------------------------------------------
%                             FLIP TO SCREEN 
%-------------------------------------------------------------------------

% Flip to the screen
vbl  = Screen('Flip', window, vbl + (waitframes - 0.5) * ifi);
% Increment the time
time = time + ifi;

%-------------------------------------------------------------------------
%                           Click delay and lag 
%-------------------------------------------------------------------------

    % Get the current position of the mouse %
    [x, y, buttons] = GetMouse(window);

    % Clamp the values at the maximum values of the screen in X and Y %
    x = min(x, screenXpixels);
    y = min(y, screenYpixels);
  
  if buttons == [1 0 0]
      LagOn = true;
  end 

  if LagOn == true
      Lag = [Lag + 1];
  end 
  if Lag == ClickDelay
        [lagx, lagy, buttons] = GetMouse(window);        
        inside = IsInRect(lagx, lagy, TargetCirc);         
        if inside == 1
            TotalShots = TotalShots + 1; 
            hits = hits + 1;
            TargetHit = 1; 
            WaitSecs(.167)
            buttons = [0 0 0];
            Lag = 0;
            LagOn = false;
        elseif inside == 0 

            TotalShots = TotalShots + 1;
            WaitSecs(.167)
            buttons = [0 0 0];
            Lag = 0;
            LagOn = false;
        end 
        sound(d, 16384)
  end 
buttons = [0 0 0];  
end 

%-------------------------------------------------------------------------
%                          FILL RESPONSE MATRIX  
%-------------------------------------------------------------------------
ShowCursor
% Record trial data into the matrix %
respMat (1, trial) = TrialNumber;
respMat (2, trial) = TotalShots;
respMat (3, trial) = NumberOfMisses; 

end 

%-------------------------------------------------------------------------
%                           PRESENT SCORES 
%-------------------------------------------------------------------------

% Draw a red border %
Screen('FrameRect', window, red, windowRect, 5); 

% Score Text Parameters %
Screen('TextSize', window, 50);
Screen('TextFont', window, 'Arial'); 
Screen('TextStyle', window, 0);

% Hit Accuracy % 
HitAccuracy = hits/TotalShots; 
HitAccuracyTransform = HitAccuracy * 100;
HitAccuracyTransform = round(HitAccuracyTransform, 1);

% Hit Accuracy string % 
HitAccuracyString = ['Hit Accuracy (Hits/Total Shots): ' ...
num2str(HitAccuracyTransform) '%'];
DrawFormattedText(window, HitAccuracyString, 50, 450, red);

% Press enter to finish % 
DrawFormattedText(window, 'Press the spacebar to finish', 50, 850, white);

% Flip to the screen %
Screen('Flip', window);

ScoreMat = nan(1, 2); 
ScoreMat(1, 1) = Blocks;
ScoreMat(1, 2) = HitAccuracyTransform; 
WholeScoreMat = [WholeScoreMat; ScoreMat]; 
KbWait
end 

%-------------------------------------------------------------------------
%                       Data Save & Thank you 
%-------------------------------------------------------------------------

WaitSecs(0.2); 

% Draw the welcome message to the screen % 
Screen('TextSize', window, 35);
DrawFormattedText(window, ['You have completed this phase. Please press the spacebar once.\n\n' ...
    'The programme will pause, please notify the experimenter.'],...
    'Center', 'Center', white);

% Draw a red border %
Screen('FrameRect', window, red, windowRect, 5);

% Flip to the screen % 
Screen('flip', window);

KbWait

%--------------       END     -------------------------------

% IMPORTANT - CHANGE THE PARTICIPANT NUMBER BEFORE EVERY PARTICIPANT OR
% THEIR DATA WILL BE OVERWRITTEN    

xlswrite('P1STA1Exp.xlsx', WholeScoreMat);

sca;
psychrethrow(psychlasterror);
