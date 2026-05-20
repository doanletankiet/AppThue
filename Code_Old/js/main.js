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

let uid = null;
firebase.auth().onAuthStateChanged((user) => {
  if (user) {
    uid = user.uid;

    firebase.database().ref('users/' + uid + '/balance').once('value')
      .then(snapshot => {
        const fbBalance = Number(snapshot.val() || 0);
        localStorage.setItem("balance", fbBalance);
        updateBalanceUI({ syncToFirebase: false });
        updateTimerUI();

        const tripStart = localStorage.getItem("tripStart");
        if (tripStart && !timerInterval) {
          startTimer();
          document.getElementById("returnButton").style.display = "block";
        }
      });

    firebase.database().ref('users/' + uid).once('value')
      .then((snapshot) => {
        const userData = snapshot.val();
        if (userData) {
          document.getElementById("user-name").innerText = userData.name;
          document.getElementById("user-email").innerText = userData.email;
          document.getElementById("user-phone").innerText = userData.phone;
          const fbBalance = Number(userData.balance || 0);
          localStorage.setItem("balance", fbBalance);
          updateBalanceUI({ syncToFirebase: false });
          updateTimerUI();
        }
      });

    firebase.database().ref("trips/" + uid).once("value")
      .then(snapshot => {
        const trips = snapshot.val();
        if (trips) {
          localStorage.setItem("trips", JSON.stringify(trips));
        } else {
          localStorage.removeItem("trips");
        }
      });
  } else {
    window.location.href = "page-login.html";
  }
});

function updateBalanceUI({ syncToFirebase = true } = {}) {
  const balance = Number(localStorage.getItem("balance")) || 0;
  document.getElementById("money").innerText = balance + "đ";
  if (syncToFirebase && uid) {
    firebase.database().ref("users/" + uid + "/balance").set(balance);
  }
}

let timerValue = 0;
let timerInterval = null;

function updateTimerUI() {
  const start = Number(localStorage.getItem("tripStart"));
  if (!start) return;

  const now = Date.now();
  timerValue = Math.floor((now - start) / 1000);
  const minutes = Math.floor(timerValue / 60);
  const seconds = timerValue % 60;
  document.getElementById("timer").innerText = `${minutes}:${seconds < 10 ? "0" + seconds : seconds}`;
}

const returnBtn = document.getElementById("returnButton");
returnBtn.style.display = "none";

const statusRef = firebase.database().ref("statuskey");
statusRef.on("value", (snapshot) => {
  const status = snapshot.val();
  if (status === "mở khóa") {
    returnBtn.style.display = "block";
    if (!timerInterval) startTimer();
  } else {
    returnBtn.style.display = "none";
    if (timerInterval) stopTimerAndReturn();
  }
});

function startTimer() {
  let startTimestamp = Number(localStorage.getItem("tripStart"));
  if (!startTimestamp) {
    startTimestamp = Date.now();
    localStorage.setItem("tripStart", startTimestamp.toString());

    const initialBalance = Number(localStorage.getItem("balance")) || 0;
    localStorage.setItem("initialBalance", initialBalance);
  }

  updateTimerUI();
  if (timerInterval) clearInterval(timerInterval);

  timerInterval = setInterval(() => {
    updateTimerUI();

    const initialBalance = Number(localStorage.getItem("initialBalance") || 0);
    const tripStart = Number(localStorage.getItem("tripStart") || 0);
    const now = Date.now();
    const elapsedSeconds = Math.floor((now - tripStart) / 1000);
    const deducted = elapsedSeconds * 3;

    let newBalance = Math.max(initialBalance - deducted, 0);
    localStorage.setItem("balance", newBalance);
    updateBalanceUI();

    if (newBalance === 0) {
      alert("Bạn đã hết tiền!");
      updateStatusKey("đóng khóa");
      stopTimerAndReturn();
    }
  }, 1000);
}

function stopTimerAndReturn() {
  if (timerInterval) {
    clearInterval(timerInterval);
    timerInterval = null;
  }

  const start = Number(localStorage.getItem("tripStart"));
  const end = Date.now();
  timerValue = Math.floor((end - start) / 1000);
  localStorage.removeItem("tripStart");

  const amount = timerValue * 3;
  localStorage.setItem("amount", amount);

  let balance = Number(localStorage.getItem("balance")) || 0;
  balance = Math.max(balance - amount, 0);
  localStorage.setItem("balance", balance);

  if (uid) {
    firebase.database().ref("users/" + uid + "/balance").set(balance)
      .then(() => {
        console.log("Balance updated on Firebase after returning bike:", balance);
      })
      .catch(err => {
        console.error("Error updating balance to Firebase:", err);
      });
  }

  const trip = {
    time: timerValue,
    amount: amount,
    timestamp: new Date().toISOString(),
  };

  firebase.database().ref("trips/" + uid).push(trip);

  timerValue = 0;
  updateTimerUI();
  updateStatusKey("đóng khóa");

  setTimeout(() => {
    window.location.href = "transaction.html";
  }, 1000);
}

function monitorStatusKey() {
  const statusRef = firebase.database().ref("statuskey");
  statusRef.on("value", (snapshot) => {
    const status = snapshot.val();
    if (status === "mở khóa" && !timerInterval) {
      startTimer();
    } else if (status === "đóng khóa" && timerInterval) {
      stopTimerAndReturn();
    }
  });
}

function updateStatusKey(status) {
  firebase.database().ref("statuskey").set(status);
}

document.addEventListener("DOMContentLoaded", function () {
  updateBalanceUI();
  monitorStatusKey();
  const tripStart = localStorage.getItem("tripStart");
  if (tripStart && !timerInterval) {
    startTimer();
    document.getElementById("returnButton").style.display = "block";
  }

  setInterval(() => {
    updateBalanceUI({ syncToFirebase: false });
  }, 1000);

  const returnBtn = document.getElementById("returnButton");
  if (returnBtn) {
    returnBtn.addEventListener("click", () => {
      if (confirm("Bạn có chắc chắn muốn trả xe?")) {
        stopTimerAndReturn();
      }
    });
  }
});
