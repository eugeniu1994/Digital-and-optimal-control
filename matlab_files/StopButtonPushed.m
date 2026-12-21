
function StopButtonPushed(~, ~, serialcoms)
% Stop Button Callback function for real time plotting of MinSeg data
    configureCallback(serialcoms, "off")
end


