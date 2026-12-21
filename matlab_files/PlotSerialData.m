%% NOTICE
% THIS IS A TEMPLATE FILE, YOU ARE NOT GOING TO USE THIS

% you should not edit this file, only run it
% if there is a problem, it is most likely due to either:
% A - wrong plotting script, make sure to use the one for the current lab
% B - wrong serial communication port in SerialSettings.m
% C - the serial port is in use for one reason or the other

% check A and B, then if it is C, run PurgeSerialCommunications.m

close all;

%% Settings

SerialSettings;

BAUD_RATE = 9600;
N_VARIABLES = 4;

message_length = N_VARIABLES+1;


%% Init
               
% setup animated lines for animation plots
cmap = jet(N_VARIABLES);
line_list = [animatedline('color',cmap(1,:))];
for i=2:N_VARIABLES
    line_list(i) = animatedline('color',cmap(i,:));
end

% open the serial communication
serialp = serialport(SERIAL_PORT, BAUD_RATE);

% start matlab time
tic;

% hook the serial communication callback function
DataCallback = ...
    @(source, event) SerialCallback(source, event, message_length, line_list);

% wait for 2 messages in case of missalignment of data
configureCallback(serialp, "byte", 2*message_length,...
    @(source, event) DataCallback(source, event));

% get handle to current figure
f_handle = gcf;

% plot options
grid on

% UI control buttons with callback hooks

clear_button = uicontrol('Position', [10, 10, 60, 20]);
clear_button.String = "Clear";
clear_button.Callback = @(src, event)...
    ClearButtonPushed(src, event, line_list, N_VARIABLES);

stop_button = uicontrol('Position', [80, 10, 60, 20]);
stop_button.String = "STOP";
stop_button.Callback = @(src, event) StopButtonPushed(src, event, serialp);


%% Clean up

% wait for figure to be closed, then end serial communication
waitfor(f_handle)
delete(serialp)


%% Serial Callback function
function SerialCallback(source, ~, message_length, line_list)

    % first data point should be inf
    signals = read(source, message_length, "single");
    
    % handle mislaignment of data package
    if signals(1) ~= Inf
        % flush the serial until alignment is fixed
        data = signals(1);
        while data ~= Inf
            data = read(source, 1, "single");
        end
        signals(2:message_length) = read(source, message_length-1, "single");
    end
    
    % replace inf with time from matlab
    signals(1) = toc;
    
    % plotting
    for i=1:message_length-1
        line_handle = line_list(i);
        addpoints(line_handle, signals(1), signals(i+1));
    end
    
    drawnow;
end

%% Clear Button Callback function
function ClearButtonPushed(~,~, line_list, num_lines)
    for i=1:num_lines
      line_handle = line_list(i);
      clearpoints(line_handle);
    end
    tic;
end

%% Stop Button Callback function
function StopButtonPushed(~, ~, serialcoms)
    configureCallback(serialcoms, "off")
end

    
    
