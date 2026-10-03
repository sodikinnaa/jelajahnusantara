import json

title = "Jelajah Nusantara"
short_desc = "Belajar sejarah Indonesia dengan kuis edukasi offline yang seru dan interaktif!"

full_desc = """Selamat datang di Jelajah Nusantara! Aplikasi game edukasi sejarah Indonesia yang interaktif, menyenangkan, dan sepenuhnya OFFLINE!

Jelajahi berbagai materi sejarah nusantara (lesson) dengan cara yang tidak membosankan. Uji pengetahuanmu melalui berbagai mode permainan seperti Pilihan Ganda (MCQ) dan Benar/Salah (True/False). 

FITUR UTAMA:
- Offline Sepenuhnya: Mainkan di mana saja dan kapan saja tanpa butuh koneksi internet. Tanpa iklan (No Ads) yang mengganggu konsentrasi belajarmu!
- Materi (Lesson) Sejarah: Pelajari peristiwa dan tokoh penting dalam sejarah Indonesia melalui ringkasan yang menarik.
- Kuis Beragam: Tantang dirimu dengan mode Pilihan Ganda (MCQ) dan Benar/Salah (True/False).
- Sistem Progresi Seru: Kumpulkan XP dan Koin dari setiap jawaban benar! 
- Sistem Nyawa (Lives): Hati-hati saat menjawab! Kesalahan akan mengurangi nyawamu.
- Simpan Progres (Progress): Lanjutkan petualangan belajarmu kapan pun kamu mau dengan fitur penyimpanan progres.

Jelajah Nusantara dirancang khusus untuk membuat pembelajaran sejarah menjadi pengalaman bermain game yang seru. Cocok untuk semua kalangan yang ingin mengingat kembali dan menambah wawasan tentang sejarah bangsa Indonesia.

Download sekarang dan mulai petualangan sejarahmu di Jelajah Nusantara!"""

assert len(title) <= 30, f"Title length {len(title)} exceeds 30"
assert len(short_desc) <= 80, f"Short desc length {len(short_desc)} exceeds 80"
assert len(full_desc) <= 4000, f"Full desc length {len(full_desc)} exceeds 4000"

data = {
    "title": title,
    "short_description": short_desc,
    "full_description": full_desc,
    "metadata": {
        "title_length": len(title),
        "short_description_length": len(short_desc),
        "full_description_length": len(full_desc)
    }
}

with open('/home/dev/workspace/sodikin/game/store-listing/metadata/listing-id.json', 'w') as f:
    json.dump(data, f, indent=4)

with open('/home/dev/workspace/sodikin/game/store-listing/metadata/listing-id.txt', 'w') as f:
    f.write(f"Title ({len(title)}/30):\n{title}\n\n")
    f.write(f"Short Description ({len(short_desc)}/80):\n{short_desc}\n\n")
    f.write(f"Full Description ({len(full_desc)}/4000):\n{full_desc}\n")

print("Generated texts successfully!")
