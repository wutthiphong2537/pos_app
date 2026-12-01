# Uploads an APK (or JSON) to Firebase Storage and returns a stable download URL.
# Auth is `gcloud auth print-access-token` for a principal that can write the bucket.
require "json"
require "net/http"
require "open3"
require "securerandom"
require "tempfile"
require "uri"

module FirebaseStorageApk
  BUCKET = "pos-app-3f0c4.firebasestorage.app"

  module_function

  def upload(file_path, object_name, content_type: "application/vnd.android.package-archive")
    raise "File not found: #{file_path}" unless File.file?(file_path)

    token = gcloud_token
    download_token = existing_download_token(token, object_name) || SecureRandom.uuid
    put_object(token, object_name, file_path, content_type)
    set_download_token(token, object_name, download_token)
    download_url(object_name, download_token)
  end

  def upload_json(payload, object_name)
    Tempfile.create(["version", ".json"]) do |file|
      file.write(JSON.generate(payload))
      file.flush
      upload(file.path, object_name, content_type: "application/json")
    end
  end

  def gcloud_token
    output, status = Open3.capture2("gcloud", "auth", "print-access-token")
    raise "gcloud auth login is required" unless status.success?

    output.strip
  end

  def existing_download_token(token, object_name)
    response = request(token, Net::HTTP::Get, object_uri(object_name))
    return nil if response.code == "404"
    raise_http("read metadata", response) unless response.is_a?(Net::HTTPSuccess)

    body = JSON.parse(response.body)
    tokens = body.dig("metadata", "firebaseStorageDownloadTokens").to_s
    tokens.split(",").map(&:strip).find { |value| !value.empty? }
  end

  def put_object(token, object_name, file_path, content_type)
    uri = URI("https://storage.googleapis.com/upload/storage/v1/b/#{BUCKET}/o")
    uri.query = URI.encode_www_form(uploadType: "media", name: object_name)
    File.open(file_path, "rb") do |file|
      response = request(token, Net::HTTP::Post, uri, file, content_type)
      raise_http("upload", response) unless response.is_a?(Net::HTTPSuccess)
    end
  end

  def set_download_token(token, object_name, download_token)
    response = request(
      token,
      Net::HTTP::Patch,
      object_uri(object_name),
      JSON.generate(metadata: { firebaseStorageDownloadTokens: download_token }),
      "application/json"
    )
    raise_http("set download token", response) unless response.is_a?(Net::HTTPSuccess)
  end

  def download_url(object_name, download_token)
    encoded = URI.encode_www_form_component(object_name)
    "https://firebasestorage.googleapis.com/v0/b/#{BUCKET}/o/#{encoded}?alt=media&token=#{download_token}"
  end

  def object_uri(object_name)
    URI("https://storage.googleapis.com/storage/v1/b/#{BUCKET}/o/#{URI.encode_www_form_component(object_name)}")
  end

  def request(token, method, uri, body = nil, content_type = nil)
    Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 600, open_timeout: 30) do |http|
      req = method.new(uri)
      req["Authorization"] = "Bearer #{token}"
      if body.is_a?(File)
        req["Content-Type"] = content_type
        req["Content-Length"] = body.size.to_s
        req.body_stream = body
      elsif body
        req["Content-Type"] = content_type
        req.body = body
      end
      http.request(req)
    end
  end

  def raise_http(action, response)
    raise "#{action} failed: #{response.code} #{response.body}"
  end
end
