function fn() {
  var env = karate.env || 'dev';
  karate.log('karate.env =', env);

  var config = {
    env: env,
    // API REST de la tienda demo
    baseUrl: 'https://api.demoblaze.com',
    // El API exige este header (validación tipo CORS): sin él responde 400
    origin: 'https://www.demoblaze.com',
    timeout: 15000
  };

  // Cabeceras comunes a todas las peticiones
  karate.configure('headers', {
    Origin: config.origin,
    Referer: config.origin + '/',
    Accept: 'application/json'
  });

  // Reintentos ante errores transitorios del servidor público (502/503/504)
  karate.configure('retry', { count: 3, interval: 1000 });

  karate.configure('connectTimeout', config.timeout);
  karate.configure('readTimeout', config.timeout);

  return config;
}
