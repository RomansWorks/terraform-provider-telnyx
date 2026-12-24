resource "telnyx_stt_integration" "inhouse" {
  name          = "inhouse-asr"
  websocket_url = "wss://asr.example.com/stream"
  models = [{
    name                = "inhouse-v2"
    supported_languages = ["en", "es"]
  }]
  default_model = "inhouse-v2"
  visibility    = "private"
}
