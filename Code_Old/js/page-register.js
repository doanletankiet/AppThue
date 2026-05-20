// Firebase config của bạn
const firebaseConfig = {
  apiKey: "AIzaSyCgIdFXjjgRoym-zGAH3STrGZws1MnVTD8",
  authDomain: "thuexedap-fb1fa.firebaseapp.com",
  databaseURL: "https://thuexedap-fb1fa-default-rtdb.asia-southeast1.firebasedatabase.app",
  projectId: "thuexedap-fb1fa",
  storageBucket: "thuexedap-fb1fa.firebasestorage.app",
  messagingSenderId: "78988661823",
  appId: "1:78988661823:web:6a0527d2ea75a3f4b2548a"
};

// Khởi tạo Firebase
if (!firebase.apps.length) {
  firebase.initializeApp(firebaseConfig);
}

// Lấy phần tử DOM
const inputName = document.querySelector(".input-signup-name");
const inputEmail = document.querySelector(".input-signup-username");
const inputPassword = document.querySelector(".input-signup-password");
const inputPhone = document.getElementById("input-signup-phone");
const btnRegister = document.querySelector(".signup__signInButton");
const notification = document.getElementById("notification");

btnRegister.addEventListener("click", (e) => {
  e.preventDefault();

  // Lấy dữ liệu người dùng nhập
  const name = inputName.value.trim();
  const email = inputEmail.value.trim();
  const password = inputPassword.value.trim();
  const phone = inputPhone.value.trim();

  // Kiểm tra dữ liệu không được để trống
  if (!name || !email || !password || !phone) {
    notification.innerHTML = `<div class="alert alert-danger">Vui lòng nhập đầy đủ thông tin.</div>`;
    return;
  }

  // Tạo user với Firebase Authentication
  firebase.auth().createUserWithEmailAndPassword(email, password)
    .then((userCredential) => {
      const user = userCredential.user;

      // Lưu thêm thông tin user vào Realtime Database theo UID user
      firebase.database().ref('users/' + user.uid).set({
        name: name,
        email: email,
        phone: phone,
        createdAt: new Date().toISOString()
      })
      .then(() => {
        // Gửi email xác nhận
        user.sendEmailVerification()
          .then(() => {
            notification.innerHTML = `<div class="alert alert-success">Đăng ký thành công! Vui lòng kiểm tra email để xác nhận tài khoản.</div>`;
            setTimeout(() => {
              window.location.href = "page-login.html";
            }, 3000);
          })
          .catch((error) => {
            notification.innerHTML = `<div class="alert alert-danger">Lỗi gửi email xác nhận: ${error.message}</div>`;
          });
      })
      .catch((error) => {
        notification.innerHTML = `<div class="alert alert-danger">Lỗi lưu thông tin người dùng: ${error.message}</div>`;
      });

    })
    .catch((error) => {
      notification.innerHTML = `<div class="alert alert-danger">Lỗi đăng ký: ${error.message}</div>`;
    });
});
