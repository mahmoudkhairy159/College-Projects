import 'bootstrap/js/dist/collapse';
import 'bootstrap/js/dist/dropdown';

document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('[data-flash]').forEach((message) => {
    setTimeout(() => {
      message.classList.remove('show');
      setTimeout(() => message.remove(), 300);
    }, 2000);
  });
});
