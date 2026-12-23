{
  lib,
  romm,
  rom-converto,
}:
romm.overrideAttrs (finalAttrs: old: {
  postInstall = (old.postInstall or "") + ''
    rm "$out/bin/romm-watcher"
    wrap ${finalAttrs.passthru.pythonEnv}/bin/python romm-watcher \
      --add-flags ${./watch-library.py}
    for program in romm romm-worker romm-scan-worker romm-streaming-worker romm-scheduler romm-watcher romm-startup; do
      wrapProgram "$out/bin/$program" --prefix PATH : ${lib.makeBinPath [ rom-converto ]}
    done
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    ${finalAttrs.passthru.pythonEnv}/bin/python <<'PY'
    from redis.asyncio import Redis
    from redis.maint_notifications import MaintNotificationsConfig

    client = Redis.from_url(
        "redis://localhost:1",
        maint_notifications_config=MaintNotificationsConfig(enabled=False),
    )
    client.connection_pool.get_available_connection()
    PY
    runHook postInstallCheck
  '';
})
