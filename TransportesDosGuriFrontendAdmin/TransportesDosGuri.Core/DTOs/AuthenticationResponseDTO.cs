using System;
using System.Collections.Generic;
using System.Text;
using System.Text.Json.Serialization;

namespace TransportesDosGuri.Core.DTOs
{
    public class AuthenticationResponseDTO
    {
        [JsonPropertyName("token")]
        public string? Token { get; set; }

        [JsonPropertyName("personName")]
        public string? PersonName { get; set; }

        [JsonPropertyName("email")]
        public string? Email { get; set; }

        [JsonPropertyName("tokenExpiration")]
        public DateTime TokenExpiration { get; set; }

        [JsonPropertyName("refreshToken")]
        public string? RefreshToken { get; set; }

        [JsonPropertyName("refreshTokenExpirationDateTime")]
        public DateTime RefreshTokenExpirationDateTime { get; set; }
    }
}
