{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  brotli,
  certifi,
  pycryptodome,
  pyopenssl,
  pyparsing,
  requests,
  requests-toolbelt,
  websocket-client,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "cloudscraper-enhanced";
  version = "3.0.0";
  pyproject = true;

  src = fetchPypi {
    pname = "cloudscraper_enhanced";
    inherit (finalAttrs) version;
    hash = "sha256-gIIkGHawBNaDRaeRG1lMh6asGjH9sTYGEx57HAjqZBg=";
  };

  build-system = [ setuptools ];

  # js2py is insecure and unavailable in nixpkgs. Use the bundled native interpreter.
  pythonRemoveDeps = [ "js2py" ];
  postPatch = ''
    substituteInPlace cloudscraper/__init__.py \
      --replace-fail "kwargs.pop('interpreter', 'js2py')" "kwargs.pop('interpreter', 'native')"
  '';

  dependencies = [
    brotli
    certifi
    pycryptodome
    pyopenssl
    pyparsing
    requests
    requests-toolbelt
    websocket-client
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  disabledTests = [
    # Makes requests to httpbin.org.
    "TestIntegration"
    # The mock response lacks a text body and the session refresh hangs on repeated 403s.
    "test_403_handling"
  ];

  pythonImportsCheck = [
    "cloudscraper"
    "cloudscraper.interpreters.native"
  ];

  meta = {
    description = "Enhanced Python HTTP client for sites using Cloudflare";
    homepage = "https://github.com/VeNoMouS/cloudscraper";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
