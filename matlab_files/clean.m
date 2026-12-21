% you can run this file by simply typing the following to the command line:
% clean

% this file will get rid of all the automatically generated files to make
% the folder a bit cleaner

% DO NOT MODIFY THIS CODE UNLESS YOU KNOW WHAT YOU ARE DOING
% these commands do not ask for permissions and their effects
% are permanent and cannot be reversed

delete *.eep
delete *.elf
delete *.hex
delete *.slxc
delete *.autosave
delete *.asv

try
    rmdir slprj s
catch ME
    if (strcmp(ME.identifier,'MATLAB:RMDIR:NotADirectory'))
        % all good
    else
        rethrow(ME)
    end
end

try
    rmdir *_ert_rtw s
catch ME
    if (strcmp(ME.identifier,'MATLAB:RMDIR:NotADirectory'))
        % all good
    else
        rethrow(ME)
    end
end