import React, { Fragment, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import { GoogleOAuthProvider, GoogleLogin } from '@react-oauth/google';
import { jwtDecode } from "jwt-decode";
import "../assets/css/Login.css";
import config from "../config";

const Login = ({ setAuth }) => {
  const navigate = useNavigate();
  const [inputs, setInputs] = useState({
    email: "",
    password: ""
  });

  const { email, password } = inputs;

  // Gestionnaire de connexion Google
  const handleGoogleSuccess = async (credentialResponse) => {
    try {
      const decoded = jwtDecode(credentialResponse.credential);
      console.log('Google sign-in successful:', {
        name: decoded.name,
        email: decoded.email
      });

      const body = {
        email: decoded.email,
        google_id: decoded.sub,
        name: decoded.name
      };

      const response = await fetch(`${config.API_URL}/auth/google`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(body)
      });

      const parseRes = await response.json();

      if (parseRes.token) {
        localStorage.setItem("token", parseRes.token);
        localStorage.setItem("role", parseRes.role);
        setAuth(true, parseRes.role);
        toast.success("Connexion avec Google réussie");

        // Redirection en fonction du rôle
        switch (parseRes.role) {
          case "admin":
            navigate("/dashboard-admin");
            break;
          case "manager":
            navigate("/dashboard-manager");
            break;
          case "rh":
            navigate("/dashboard-hr");
            break;
          case "employee":
            navigate("/dashboard-employee");
            break;
          default:
            navigate("/dashboard-user");
        }
      } else {
        setAuth(false);
        toast.error(parseRes);
      }
    } catch (err) {
      console.error('Google sign-in error:', err);
      toast.error("La connexion avec Google a échoué");
    }
  };

  const handleGoogleFailure = () => {
    toast.error("La connexion avec Google a échoué");
  };

  const onChange = (e) => {
    setInputs({ ...inputs, [e.target.name]: e.target.value });
  };

  const onSubmitForm = async (e) => {
    e.preventDefault();

    // Validation bypassed for ReCAPTCHA
    // if (!captchaToken) {
    //   ...
    // }

    try {
      const body = { email, password };
      const response = await fetch(`${config.API_URL}/auth/login`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(body)
      });

      const parseRes = await response.json();
      if (parseRes.token) {
        localStorage.setItem("token", parseRes.token);
        localStorage.setItem("role", parseRes.role);
        setAuth(true, parseRes.role);
        toast.success("Connexion réussie");

        // Redirection en fonction du rôle
        if (parseRes.role === "admin") {
          navigate("/dashboard-admin");
        } else if (parseRes.role === "manager") {
          navigate("/dashboard-manager");
        } else if (parseRes.role === "rh") {
          navigate("/dashboard-hr");
        } else if (parseRes.role === "employee") {
          navigate("/dashboard-employee");
        } else {
          navigate("/dashboard-user");
        }
      } else {
        setAuth(false);
        toast.error(parseRes);
      }
    } catch (err) {
      console.error(err.message);
      toast.error("Erreur lors de la connexion");
    }
  };

  return (
    <Fragment>
      <div className="login-container">
        <h1>Login</h1>
        <form onSubmit={onSubmitForm}>
          <input
            className="input-field"
            type="email"
            name="email"
            placeholder="Email"
            value={email}
            onChange={onChange}
            required
          />
          <input
            className="input-field"
            type="password"
            name="password"
            placeholder="Password"
            value={password}
            onChange={onChange}
            required
          />

          <button
            type="submit"
            style={{
              marginTop: '20px',
              padding: '12px 24px',
              fontSize: '16px',
              borderRadius: '4px',
              backgroundColor: '#4CAF50',
              color: 'white',
              border: 'none',
              cursor: 'pointer',
              transition: 'all 0.3s ease',
              width: '100%',
              fontWeight: 'bold',
              boxShadow: '0 2px 4px rgba(0,0,0,0.1)'
            }}
            disabled={false}
          >
            Se connecter
          </button>
        </form>

        <div style={{ marginTop: '20px', display: 'flex', flexDirection: 'column', gap: '10px', alignItems: 'center' }}>
          <Link to="/register">Register</Link>
          <Link to="/forgot-password">Forgot Password?</Link>
          <div className="google-login-container" style={{ marginTop: '20px', textAlign: 'center' }}>
            <p style={{ marginBottom: '10px' }}>Or login with:</p>
            <GoogleLogin
              clientId={config.GOOGLE_CLIENT_ID}
              onSuccess={handleGoogleSuccess}
              onError={handleGoogleFailure}
              theme="filled_blue"
              size="large"
              text="signin_with"
              shape="rectangular"
              width="300"
              useOneTap={false}
            />
          </div>
        </div>
      </div>
    </Fragment>
  );
};

export default Login;