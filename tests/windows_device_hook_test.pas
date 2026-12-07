program WindowsDeviceHookTest;
{$mode objfpc}{$H+}
uses Windows, SysUtils, SDL2, UWindowsDeviceNotify;

var
  Window: PSDL_Window;
  Info: TSDL_SysWMinfo;

procedure Check(Value: Boolean; const Why: String);
begin
  if not Value then begin WriteLn('FAIL: ', Why); Halt(1); end;
  WriteLn('PASS: ', Why);
end;

procedure PostAndPump(Msg: UINT; Param: WPARAM);
begin
  Check(PostMessage(Info.win.window, Msg, Param, 0), 'posted generated Windows message');
  SDL_PumpEvents;
  SDL_Delay(250);
end;

begin
  Check(SDL_Init(SDL_INIT_VIDEO) = 0, 'SDL video initialized');
  Window := SDL_CreateWindow('Generated hidden hook fixture', 0, 0, 64, 64, SDL_WINDOW_HIDDEN);
  Check(Window <> nil, 'created hidden window');
  FillChar(Info, SizeOf(Info), 0);
  SDL_GetVersion(@Info.version);
  Check(SDL_GetWindowWMInfo(Window, @Info) = SDL_TRUE, 'obtained native window info');
  InitWindowsDeviceNotifications;
  try
    SDL_PumpEvents;
    SDL_Delay(250);
    CheckAndResetAudioDeviceChangePending;
    PostAndPump(WM_NULL, 0);
    Check(not CheckAndResetAudioDeviceChangePending, 'irrelevant message does not schedule refresh');
    // WM_DEVICECHANGE / DBT_DEVNODES_CHANGED carry no device-interface pointer.
    PostAndPump($0219, $0007);
    Check(CheckAndResetAudioDeviceChangePending, 'WM_DEVICECHANGE reaches production SDL hook');
    Check(not CheckAndResetAudioDeviceChangePending, 'notification consumed once');
    FinalizeWindowsDeviceNotifications;
    PostAndPump($0219, $0007);
    Check(not CheckAndResetAudioDeviceChangePending, 'finalization disables notification hook');
  finally
    FinalizeWindowsDeviceNotifications;
    SDL_DestroyWindow(Window);
    SDL_Quit;
  end;
end.
