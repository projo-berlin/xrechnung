require "test_helper"

describe Xrechnung::AdditionalDocumentReference do
  it "embeds the PDF as base64 that decodes to the original bytes" do
    pdf = "%PDF-1.4 <äöü & more>".b
    xml = to_xml(Xrechnung::AdditionalDocumentReference.new(id: "Rechnung 1 & 2.pdf", base64_blob: Base64.strict_encode64(pdf)))

    blob = xml[%r{<cbc:EmbeddedDocumentBinaryObject [^>]*>(.*?)</cbc:EmbeddedDocumentBinaryObject>}m, 1]
    assert_equal pdf, Base64.decode64(blob)
    assert_includes xml, 'filename="Rechnung 1 &amp; 2.pdf"'
  end

  # Rails sets Regexp.timeout to 1s. Builder's escaping runs one regex over the whole text,
  # so a PDF of about 100 MB timed out in production.
  it "embeds a large PDF without running the regex escaping over it" do
    blob = Base64.strict_encode64(Random.bytes(5 * 1024 * 1024))
    previous_timeout = Regexp.timeout
    Regexp.timeout = 0.001

    xml = to_xml(Xrechnung::AdditionalDocumentReference.new(id: "large.pdf", base64_blob: blob))

    assert xml.include?(blob), "expected the XML to contain the base64 blob"
  ensure
    Regexp.timeout = previous_timeout
  end
end
