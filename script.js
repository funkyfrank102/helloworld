const greetButton = document.getElementById('greetButton');
const messageEl = document.getElementById('message');
greetButton.addEventListener('click', () => {
  messageEl.textContent = 'Hello from your web app!';
});
