function focusNext(currentInput) {
    const maxLength = parseInt(currentInput.getAttribute("maxlength"), 10);
    const currentLength = currentInput.value.length;
  
    if (currentLength >= maxLength) {
      const nextInput = currentInput.nextElementSibling;
      if (nextInput) {
        nextInput.focus();
      }
    }
  }
  
  function resendOTP() {
    // Implement OTP resend logic here (possibly using Axios to communicate with the server)
  }
  
  // Function to verify OTP
  const verify_otp = async () => {
    try {
      // Get the email parameter from the URL
      const urlParams = new URLSearchParams(window.location.search);
      const email = urlParams.get("email");
      console.log(email);
  
      const otp =
        document.getElementById("otpInput1").value +
        document.getElementById("otpInput2").value +
        document.getElementById("otpInput3").value +
        document.getElementById("otpInput4").value;
  
      console.log(otp)
  
      const formData = new FormData();
      formData.append("mail", email);
      formData.append("otp", otp);
  
      const response = await axios.put(
        "http://localhost:4000/user/verify",
        formData
      );
  
      // console.log(response);
      document.getElementById("messageContainer").innerHTML = '<div class="success-message">Xác nhận OTP thành công.</div>';
      setTimeout(() => {
        window.location.href = "page-login.html";
    }, 2000);
    } catch (error) {
      // console.log(error);
      document.getElementById("messageContainer").innerHTML = `<div class="error-message">Xác nhận OTP thất bại. </div>`;
    }
  };
  
  document.getElementById("verify_otp").addEventListener("click", verify_otp);
  