
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>카메라 뷰어</title>

  <style>
    * {
      box-sizing: border-box;
    }

    body {
      margin: 0;
      font-family: Arial, sans-serif;
      background: #111827;
      color: white;
      display: flex;
      justify-content: center;
      align-items: center;
      min-height: 100vh;
      padding: 20px;
    }

    .container {
      width: 100%;
      max-width: 850px;
      background: #1f2937;
      padding: 25px;
      border-radius: 18px;
      box-shadow: 0 10px 35px rgba(0,0,0,0.3);
      text-align: center;
    }

    h1 {
      margin-top: 0;
    }

    .video-box {
      width: 100%;
      background: #000;
      border-radius: 14px;
      overflow: hidden;
      aspect-ratio: 16 / 9;
      display: flex;
      justify-content: center;
      align-items: center;
      position: relative;
    }

    video {
      width: 100%;
      height: 100%;
      object-fit: contain;
      display: none;
      background: black;
    }

    .placeholder {
      color: #9ca3af;
      padding: 20px;
    }

    .buttons {
      display: flex;
      gap: 12px;
      justify-content: center;
      flex-wrap: wrap;
      margin-top: 20px;
    }

    button {
      border: none;
      padding: 14px 25px;
      font-size: 16px;
      border-radius: 10px;
      cursor: pointer;
      font-weight: bold;
      transition: 0.2s;
    }

    button:hover {
      opacity: 0.85;
    }

    #startBtn {
      background: #22c55e;
      color: white;
    }

    #stopBtn {
      background: #ef4444;
      color: white;
    }

    button:disabled {
      opacity: 0.45;
      cursor: not-allowed;
    }

    #status {
      margin-top: 18px;
      padding: 12px;
      background: #374151;
      border-radius: 10px;
      color: #d1d5db;
      word-break: break-word;
    }

    .privacy {
      margin-top: 15px;
      font-size: 14px;
      color: #86efac;
      line-height: 1.6;
    }

    .error {
      color: #fca5a5 !important;
    }
  </style>
</head>

<body>

  <div class="container">

    <h1>📷 카메라 뷰어</h1>

    <div class="video-box">

      <video id="video" autoplay playsinline muted></video>

      <div id="placeholder" class="placeholder">
        카메라가 꺼져 있습니다.
      </div>

    </div>

    <div class="buttons">
      <button id="startBtn">카메라 켜기</button>
      <button id="stopBtn" disabled>카메라 끄기</button>
    </div>

    <div id="status">
      카메라 실행 대기 중
    </div>

    <div class="privacy">
      영상 및 오디오 저장 없음 · 외부 전송 없음<br>
      영상은 현재 브라우저 화면에서만 표시됩니다.
    </div>

  </div>

  <script>
    const video = document.getElementById("video");
    const placeholder = document.getElementById("placeholder");
    const statusBox = document.getElementById("status");
    const startBtn = document.getElementById("startBtn");
    const stopBtn = document.getElementById("stopBtn");

    let stream = null;

    function showStatus(message, isError = false) {
      statusBox.textContent = message;
      statusBox.className = isError ? "error" : "";
    }

    async function startCamera() {

      if (stream) {
        return;
      }

      if (!navigator.mediaDevices ||
          !navigator.mediaDevices.getUserMedia) {

        showStatus(
          "오류: 카메라 기능을 지원하지 않는 환경입니다. HTTPS 또는 지원 브라우저를 확인하세요.",
          true
        );

        return;
      }

      startBtn.disabled = true;
      showStatus("카메라 권한을 요청하고 있습니다...");

      try {

        stream = await navigator.mediaDevices.getUserMedia({
          video: {
            facingMode: "user"
          },
          audio: false
        });

        video.srcObject = stream;
        video.style.display = "block";
        placeholder.style.display = "none";

        await video.play();

        startBtn.disabled = true;
        stopBtn.disabled = false;

        showStatus("카메라가 실행 중입니다.");

      } catch (error) {

        stream = null;
        video.srcObject = null;
        video.style.display = "none";
        placeholder.style.display = "block";

        startBtn.disabled = false;
        stopBtn.disabled = true;

        let message = "카메라 실행에 실패했습니다.";

        switch (error.name) {

          case "NotAllowedError":
          case "PermissionDeniedError":
            message =
              "카메라 권한이 거부되었습니다. 브라우저 설정에서 카메라 권한을 허용하세요.";
            break;

          case "NotFoundError":
          case "DevicesNotFoundError":
            message =
              "카메라를 찾을 수 없습니다. 카메라가 연결되어 있는지 확인하세요.";
            break;

          case "NotReadableError":
          case "TrackStartError":
            message =
              "카메라가 다른 프로그램에서 사용 중일 수 있습니다. 다른 프로그램을 종료하고 다시 시도하세요.";
            break;

          case "OverconstrainedError":
            message =
              "카메라 설정을 사용할 수 없습니다. 장치 설정을 확인하세요.";
            break;

          case "SecurityError":
            message =
              "보안 문제로 카메라 접근이 차단되었습니다. HTTPS 페이지에서 실행하세요.";
            break;

          default:
            message =
              "카메라 실행 오류: " +
              (error.message || error.name || "알 수 없는 오류");
        }

        showStatus(message, true);

        console.error("Camera error:", error);
      }
    }

    function stopCamera() {

      if (stream) {

        stream.getTracks().forEach(track => {
          track.stop();
        });

        stream = null;
      }

      video.srcObject = null;
      video.style.display = "none";
      placeholder.style.display = "block";

      startBtn.disabled = false;
      stopBtn.disabled = true;

      showStatus("카메라가 종료되었습니다.");
    }

    startBtn.addEventListener("click", startCamera);
    stopBtn.addEventListener("click", stopCamera);

    window.addEventListener("pagehide", stopCamera);

  </script>

</body>
</html>
