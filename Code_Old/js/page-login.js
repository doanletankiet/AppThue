// Firebase config
const firebaseConfig = {
  apiKey: "AIzaSyCgIdFXjjgRoym-zGAH3STrGZws1MnVTD8",
  authDomain: "thuexedap-fb1fa.firebaseapp.com",
  databaseURL: "https://thuexedap-fb1fa-default-rtdb.asia-southeast1.firebasedatabase.app",
  projectId: "thuexedap-fb1fa",
  storageBucket: "thuexedap-fb1fa.firebasestorage.app",
  messagingSenderId: "78988661823",
  appId: "1:78988661823:web:6a0527d2ea75a3f4b2548a"
};

if (!firebase.apps.length) {
  firebase.initializeApp(firebaseConfig);
}

// DOM elements
const inputEmail = document.querySelector(".input-login-username");
const inputPassword = document.querySelector(".input-login-password");
const btnLogin = document.querySelector(".login__signInButton");
const notification = document.getElementById("notification");

btnLogin.addEventListener("click", (e) => {
  e.preventDefault();

  const email = inputEmail.value.trim();
  const password = inputPassword.value.trim();

  if (!email || !password) {
    notification.innerHTML = `<div class="alert alert-danger" role="alert">Vui lòng không để trống.</div>`;
    return;
  }

  firebase.auth().signInWithEmailAndPassword(email, password)
    .then((userCredential) => {
      const user = userCredential.user;

      if (user.emailVerified) {
        notification.innerHTML = `<div class="alert alert-success" role="alert">Đăng nhập thành công!</div>`;
        setTimeout(() => {
          window.location.href = "main.html";
        }, 2000);
      } else {
        notification.innerHTML = `<div class="alert alert-warning" role="alert">Vui lòng xác thực email trước khi đăng nhập.</div>`;
      }
    })
    .catch((error) => {
      notification.innerHTML = `<div class="alert alert-danger" role="alert">Lỗi đăng nhập: ${error.message}</div>`;
    });
});
