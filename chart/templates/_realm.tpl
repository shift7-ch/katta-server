{{- define "cryptomator-hub.realmJson" -}}
{
  {{- if .Values.keycloak.realmBootstrap.realmId }}
  "id": {{ .Values.keycloak.realmBootstrap.realmId | quote }},
  {{- end }}
  "realm": {{ .Values.hub.config.keycloakRealm | quote }},
  "displayName": "Katta Server",
  "loginTheme": "katta",
  "enabled": true,
  "sslRequired": "external",
  "defaultRole": {
    "name": "user",
    "description": "User"
  },
  "roles": {
    "realm": [
      {
        "name": "user",
        "description": "User",
        "composite": false
      },
      {
        "name": "create-vaults",
        "description": "Can create vaults",
        "composite": false
      },
      {
        "name": "admin",
        "description": "Administrator",
        "composite": true,
        "composites": {
          "realm": [
            "user",
            "create-vaults"
          ],
          "client": {
            "realm-management": [
              "realm-admin"
            ]
          }
        }
      }
    ]
  },
  "users": [
    {
      "username": {{ .Values.hub.admin.username | quote }},
      {{- with .Values.hub.admin.email }}
      "email": {{ . | quote }},
      {{- end }}
      {{- with .Values.hub.admin.firstName }}
      "firstName": {{ . | quote }},
      {{- end }}
      {{- with .Values.hub.admin.lastName }}
      "lastName": {{ . | quote }},
      {{- end }}
      "enabled": true,
      "credentials": [
        {
          "type": "password",
          "value": {{ include "cryptomator-hub.resolvedHubAdminPassword" . | quote }},
          "temporary": {{ .Values.hub.admin.passwordTemporary }}
        }
      ],
      {{- if .Values.hub.admin.passwordTemporary }}
      "requiredActions": [
        "UPDATE_PASSWORD"
      ],
      {{- end }}
      "realmRoles": [
        "admin"
      ]
    },
    {
      "username": "system",
      "email": "system@localhost",
      "enabled": true,
      "serviceAccountClientId": "cryptomatorhub-system",
      "realmRoles": [
        "admin"
      ],
      "clientRoles": {
        "realm-management": [
          "realm-admin",
          "view-system"
        ]
      }
    }
  ],
  "scopeMappings": [
    {
      "client": "cryptomatorhub",
      "roles": [
        "user",
        "create-vaults",
        "admin"
      ]
    },
    {
      "client": "cryptomator",
      "roles": [
        "user",
        {{- /* / katta start addition: the desktop client creates vaults */}}
        "create-vaults"
        {{- /* \ katta end addition */}}
      ]
    }
  ],
  "clientScopeMappings": {
    "realm-management": [
      {
        "client": "cryptomatorhub-system",
        "roles": [
          "realm-admin"
        ]
      }
    ]
  },
  "clients": [
    {{- $hubPublicUrl := trimSuffix "/" .Values.urls.hub.public -}}
    {
      "clientId": "cryptomatorhub",
      "serviceAccountsEnabled": false,
      "publicClient": true,
      "fullScopeAllowed": false,
      "name": "Katta Server",
      "enabled": true,
      "redirectUris": [
        {{ printf "%s/*" $hubPublicUrl | quote }}
      ],
      "webOrigins": [
        "+"
      ],
      "bearerOnly": false,
      "frontchannelLogout": false,
      "protocol": "openid-connect",
      "attributes": {
        "pkce.code.challenge.method": "S256"
      },
      "protocolMappers": [
        {
          "name": "aud",
          "protocol": "openid-connect",
          "protocolMapper": "oidc-audience-mapper",
          "consentRequired": false,
          "config": {
            "included.client.audience": "cryptomator",
            "id.token.claim": "false",
            "access.token.claim": "true",
            "userinfo.token.claim": "false",
            "multivalued": "true"
          }
        },
        {
          "name": "realm roles",
          "protocol": "openid-connect",
          "protocolMapper": "oidc-usermodel-realm-role-mapper",
          "consentRequired": false,
          "config": {
            "access.token.claim": "true",
            "claim.name": "realm_access.roles",
            "jsonType.label": "String",
            "multivalued": "true"
          }
        }
      ]
    },
    {
      "clientId": "cryptomator",
      "serviceAccountsEnabled": false,
      "publicClient": true,
      "fullScopeAllowed": false,
      "name": "Katta Client",
      "enabled": true,
      "redirectUris": [
        "http://127.0.0.1/*",
        "x-katta-action:oauth",
        "org.cryptomator.ios:/hub/auth",
        "org.cryptomator.android:/hub/auth"
      ],
      "webOrigins": [
        "+"
      ],
      "bearerOnly": false,
      "frontchannelLogout": false,
      "protocol": "openid-connect",
      "attributes": {
        "pkce.code.challenge.method": "S256"
      },
      "protocolMappers": [
        {
          "name": "aud",
          "protocol": "openid-connect",
          "protocolMapper": "oidc-audience-mapper",
          "consentRequired": false,
          "config": {
            "included.client.audience": "cryptomator",
            "id.token.claim": "false",
            "access.token.claim": "true",
            "userinfo.token.claim": "false",
            "multivalued": "true"
          }
        },
        {
          "name": "aud-cryptomatorvaults",
          "protocol": "openid-connect",
          "protocolMapper": "oidc-audience-mapper",
          "consentRequired": false,
          "config": {
            "included.client.audience": "cryptomatorvaults",
            "id.token.claim": "false",
            "access.token.claim": "true",
            "userinfo.token.claim": "false",
            "multivalued": "true"
          }
        },
        {
          "name": "realm roles",
          "protocol": "openid-connect",
          "protocolMapper": "oidc-usermodel-realm-role-mapper",
          "consentRequired": false,
          "config": {
            "access.token.claim": "true",
            "claim.name": "realm_access.roles",
            "jsonType.label": "String",
            "multivalued": "true"
          }
        }
      ]
    },
    {
      "clientId": "cryptomatorvaults",
      "name": "Cryptomator S3 Access",
      "serviceAccountsEnabled": false,
      "publicClient": false,
      "enabled": true,
      "clientAuthenticatorType": "client-secret",
      "secret": {{ include "katta-server.resolvedCryptomatorvaultsClientSecret" . | quote }},
      "bearerOnly": false,
      "frontchannelLogout": false,
      "standardFlowEnabled": false,
      "implicitFlowEnabled": false,
      "directAccessGrantsEnabled": false,
      "protocol": "openid-connect",
      "attributes": {
        "standard.token.exchange.enabled": "true"
      },
      "protocolMappers": [
        {
          "name": "aud",
          "protocol": "openid-connect",
          "protocolMapper": "oidc-audience-mapper",
          "consentRequired": false,
          "config": {
            "included.client.audience": "cryptomatorvaults",
            "id.token.claim": "false",
            "access.token.claim": "true",
            "userinfo.token.claim": "false",
            "multivalued": "true"
          }
        }
      ],
      "defaultClientScopes": [
        "basic"
      ],
      "optionalClientScopes": [
        "address"
      ]
    },
    {
      "clientId": "cryptomatorhub-system",
      "serviceAccountsEnabled": true,
      "publicClient": false,
      "fullScopeAllowed": false,
      "defaultClientScopes": [
        "kc-admin-api"
      ],
      "name": "Katta Server System",
      "enabled": true,
      "clientAuthenticatorType": "client-secret",
      "secret": {{ include "cryptomator-hub.resolvedSystemClientSecret" . | quote }},
      "standardFlowEnabled": false,
      "fullScopeAllowed": true,
      "protocolMappers": [
        {
          "name": "realm roles",
          "protocol": "openid-connect",
          "protocolMapper": "oidc-usermodel-realm-role-mapper",
          "consentRequired": false,
          "config": {
            "access.token.claim": "true",
            "claim.name": "realm_access.roles",
            "jsonType.label": "String",
            "multivalued": "true"
          }
        }
      ]
    }
  ],
  "browserSecurityHeaders": {
    "contentSecurityPolicy": {{ printf "frame-src 'self'; frame-ancestors 'self' %s; object-src 'none';" $hubPublicUrl | quote }}
  }
}
{{- end -}}
