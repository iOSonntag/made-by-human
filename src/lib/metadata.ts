export interface ClaimMetadata {
  claimId: string;
  standardVersion: string;
  standardUrl: string;
}

export const buildXmpString = (meta: ClaimMetadata): string =>
  `<?xpacket begin="\xef\xbb\xbf" id="W5M0MpCehiHzreSzNTczkc9d"?>
<x:xmpmeta xmlns:x="adobe:ns:meta/">
  <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
    <rdf:Description rdf:about=""
      xmlns:dc="http://purl.org/dc/elements/1.1/"
      xmlns:xmpRights="http://ns.adobe.com/xap/1.0/rights/"
      xmlns:mbh="https://madebyhuman.world/ns/1.0/">
      <mbh:claim>${meta.claimId}</mbh:claim>
      <mbh:standardVersion>${meta.standardVersion}</mbh:standardVersion>
      <mbh:standardUrl>${meta.standardUrl}</mbh:standardUrl>
      <xmpRights:UsageTerms>
        <rdf:Alt>
          <rdf:li xml:lang="x-default">Self-declaration under the Made by Human
          attribution standard. See ${meta.standardUrl}</rdf:li>
        </rdf:Alt>
      </xmpRights:UsageTerms>
    </rdf:Description>
  </rdf:RDF>
</x:xmpmeta>
<?xpacket end="w"?>`;

export const embedXmpInJpeg = (jpegBytes: Uint8Array, xmpString: string): Uint8Array =>
{
  // Validate JPEG SOI marker (0xFFD8) before allocating XMP buffers
  if (jpegBytes[0] !== 0xff || jpegBytes[1] !== 0xd8)
  {
    console.warn('Not a valid JPEG; skipping XMP embed');

    return jpegBytes;
  }

  const encoder = new TextEncoder();
  const xmpBytes = encoder.encode(xmpString);
  // XMP APP1 namespace prefix, null-terminated per XMP spec §7.6
  const xmpPrefix = encoder.encode('http://ns.adobe.com/xap/1.0/\x00');
  const markerData = new Uint8Array(xmpPrefix.length + xmpBytes.length);
  markerData.set(xmpPrefix, 0);
  markerData.set(xmpBytes, xmpPrefix.length);
  // APP1 segment length is a 16-bit big-endian value that includes the 2-byte length field;
  // max value is 65535, so usable payload is 65535 − 2 = 65533 bytes (JPEG spec §B.2.4)
  const markerLength = markerData.length + 2;
  if (markerLength > 65533)
  {
    console.warn('XMP data too large for single APP1 marker; skipping embed');

    return jpegBytes;
  }

  // 0xFF 0xE1 = APP1 marker; bytes 2–3 are the big-endian segment length
  const app1 = new Uint8Array([
    0xff, 0xe1,
    (markerLength >> 8) & 0xff,
    markerLength & 0xff,
    ...markerData,
  ]);

  // Insert APP1 immediately after the SOI (bytes 0–1) per JPEG structure
  const result = new Uint8Array(jpegBytes.length + app1.length);
  result.set(jpegBytes.slice(0, 2));
  result.set(app1, 2);
  result.set(jpegBytes.slice(2), 2 + app1.length);

  return result;
};
