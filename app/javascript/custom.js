window.speakText = function(text, speed = 1) {
  // var utterance = new SpeechSynthesisUtterance(text);
  // utterance.rate = speed; // Adjust speed here (1 is normal speed)
  // window.speechSynthesis.speak(utterance);
  fetch(`/api/gpt_read_text`, {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
              "X-CSRF-Token": document.querySelector("meta[name='csrf-token']").content
            },
            body: JSON.stringify({ text: text })
          })
            .then(response => response.json())
            .then(data => {
              const base64 = data.audio || data.result;
              const audio = new Audio("data:audio/mpeg;base64," + base64);
              audio.play().catch(err => console.error("Playback error:", err));
            })
            .catch(error => console.error(error));
}

window.speakTextRu = function(text) {
  var utterance = new SpeechSynthesisUtterance(text);
  utterance.lang = 'ru-RU'; // Set language to Russian
  window.speechSynthesis.speak(utterance);
}

