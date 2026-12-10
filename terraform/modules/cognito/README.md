# Amazon Cognito

El módulo define un User Pool y un cliente público para un frontend SPA. MFA, atributos, política de contraseñas, flujos, callbacks y validez de tokens son parámetros explícitos y requieren aprobación. El cliente no genera un secreto.

El módulo no modifica el backend ni el frontend existentes. El issuer y el ID del cliente quedan disponibles para integrar un autorizador JWT de API Gateway; la aplicación actual no se configura aquí para aceptar tokens Cognito.
