# ArteStamp 

**Decentralized Digital Art Provenance Registry on Stacks Blockchain**

ArteStamp provides artists with an immutable, blockchain-based system to establish provenance and ownership of their digital creations. Protect your art from theft and prove authenticity forever.

##  Core Features

- **Immutable Provenance**: Establish permanent proof of creation date and authorship
- **Instant Authentication**: Verify any artwork's originality in seconds
- **Creator Control**: Only original creators can update artwork descriptions
- **Batch Registration**: Register up to 10 artworks in a single transaction
- **Transparent Costs**: Clear, predictable registration fees
- **Lifetime Protection**: Your provenance record never expires

## Ideal For

- Digital artists protecting their work
- NFT creators establishing pre-mint provenance
- Photographers securing image rights
- Graphic designers documenting original work
- Gallery owners cataloging collections
- Art collectors verifying authenticity

## 🔧 Essential Functions

### Artist Functions

- `register-artwork`: Establish provenance for a single artwork
- `authenticate-artwork`: Verify artwork authenticity and details
- `modify-description`: Update your artwork's description
- `batch-register`: Register multiple artworks at once

### Query Functions

- `get-artwork-info`: Retrieve complete artwork details
- `get-original-creator`: Identify the original artist
- `is-artwork-registered`: Quick registration status check
- `get-creator-pieces`: Count artworks by a creator
- `get-stamping-price`: Current registration cost
- `get-gallery-overview`: Platform statistics

### Administrative Functions

- `update-stamping-price`: Adjust registration fees (keeper only)
- `toggle-gallery`: Enable/disable registrations (keeper only)
- `collect-fees`: Withdraw accumulated fees (keeper only)

## 💰 Pricing Structure

- Default registration: **3.0 STX** per artwork
- Batch registration: Linear scaling (3 STX × quantity)
- Authentication: **Always free for everyone**

## 🚀 Getting Started

### Protecting Your First Artwork

1. Create your digital artwork
2. Generate a SHA-256 hash of your final file
3. Call `register-artwork` with the hash and description
4. Pay the registration fee (3 STX)
5. Receive permanent blockchain proof of authorship

### Registration Example

```clarity
(contract-call? .artestamp register-artwork 
  0x9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08
  "Sunset Dreams - Digital Oil Painting - 4K Resolution - 2025")
```

### Authentication Example

```clarity
(contract-call? .artestamp authenticate-artwork 
  0x9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08)
```

## 🔒 Security & Protection

- **One-time Registration**: Each fingerprint can only be registered once
- **Creator Verification**: Only original registrants can modify descriptions
- **Immutable Timestamps**: Creation date cannot be altered
- **Public Transparency**: All registrations are publicly verifiable
- **Emergency Controls**: Gallery keeper can pause for security

## 📊 Portfolio Tracking

Monitor your artistic output:
- Total artworks registered globally
- Individual creator portfolio counts
- Registration investment tracking
- Real-time platform status

## 🛠️ Technical Details

- **Blockchain**: Stacks
- **Contract Language**: Clarity
- **Fingerprint Format**: 32-byte buffer (SHA-256 hash)
- **Description Length**: Up to 256 ASCII characters
- **Batch Capacity**: 10 artworks per transaction
- **Gas Cost**: Optimized for efficiency

## 📖 How Authentication Works

Anyone can verify artwork provenance:
1. Obtain the artwork's fingerprint (hash)
2. Call `authenticate-artwork` with the fingerprint
3. Receive instant confirmation with:
   - Original creator's address
   - Registration timestamp
   - Blockchain height
   - Artwork description
   - Registration fee paid

**No fees or registration required to authenticate!**

## 🎯 Future Enhancements

- [ ] Multi-artist collaborations
- [ ] Artwork edition tracking
- [ ] Transfer of ownership rights
- [ ] Enhanced metadata (dimensions, medium, etc.)
- [ ] Integration with NFT marketplaces
- [ ] Mobile app for on-the-go registration

## 🌐 Real-World Use Cases

### Digital Artists
Register your portfolio before sharing online to prove creation dates and prevent theft.

### NFT Creators
Establish provenance before minting to show your artwork existed prior to NFT creation.

### Photographers
Protect your original images from unauthorized use by establishing blockchain proof.

### Agencies & Studios
Catalog your entire creative output for copyright protection and client verification.

## 📝 Best Practices

1. **Register early**: Protect your work before public release
2. **Detailed descriptions**: Include title, medium, resolution, and year
3. **Hash final versions**: Only register completed, final artworks
4. **Keep records**: Store fingerprints and original files securely
5. **Batch for portfolios**: Save on fees by registering multiple works together
6. **Verify before sharing**: Show potential buyers the blockchain proof

## 🔍 Fingerprint Generation

ArteStamp uses SHA-256 hashes as artwork fingerprints. Generate yours using:

**Command Line (Linux/Mac):**
```bash
sha256sum your-artwork.jpg
```

**Command Line (Windows):**
```powershell
certutil -hashfile your-artwork.jpg SHA256
```

**Python:**
```python
import hashlib
with open('your-artwork.jpg', 'rb') as f:
    print(hashlib.sha256(f.read()).hexdigest())
```

## ⚠️ Important Information

- ArteStamp stores fingerprints and metadata, not actual artwork files
- Artists must maintain secure copies of their original files
- Blockchain provides proof of registration date, not copyright enforcement
- Registration does not replace formal copyright registration where required
- Once registered, records are permanent and cannot be deleted

## 💡 Pro Tips

- Register works-in-progress at major milestones for additional protection
- Include your website or social media in descriptions for attribution
- Create a public portfolio page linking to your ArteStamp registrations
- Use batch registration at the end of each month for cost efficiency
