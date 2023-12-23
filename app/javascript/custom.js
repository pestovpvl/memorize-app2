window.speakText = function(text, speed = 1) {
  var utterance = new SpeechSynthesisUtterance(text);
  utterance.rate = speed; // Adjust speed here (1 is normal speed)
  window.speechSynthesis.speak(utterance);
}

window.speakTextRu = function(text) {
  var utterance = new SpeechSynthesisUtterance(text);
  utterance.lang = 'ru-RU'; // Set language to Russian
  window.speechSynthesis.speak(utterance);
}

