import urllib.request
import os

assets_dir = os.path.join(os.environ['USERPROFILE'], 'Documents', 'bloom_ritual_app', 'assets', 'images')
os.makedirs(assets_dir, exist_ok=True)

images = {
    'sanctuary_bg.png': 'https://lh3.googleusercontent.com/aida/AEtjO1XJeMi99-lAfbanfGjEtnYMQttSrRTMNw7nG--E_TlK-emuMqbR4M6SGBRwxquPTeo40Ab8g-sUMhMJDo2flKl7994ZXR5sg3Ubs4WO8GW5i6xBL5CNNm4v8deZG8COsCQHt2k3ai4MOPB71vrhP4ReEbNZ23sQaGcJLtfaGepvVD7EZnfmh8NMCjGO8LfQtOq88KRoj3Q9o5p8UG2wok0-eIMoGFJY9Iycx2Xdgcg',
    'bloom_logo.png': 'https://lh3.googleusercontent.com/aida/AEtjO1X2ccChnK0IYTQ217RCKr261Mo73WNA7y6nO6Z4qZwN-57dPy7PXXzfxpe4hBDsIQ5RIwau3ZKa73XXV33uN6wJZCg6SmLOBY6VHAu1QIYj2gHNaSY3lXJGhwNhq60LG9Vxv7IqGWiQkDZXn4fA9lOpGaZnbSl_vmx-cgdeqw-wmNdNnsJH6oZ5I7HLFG6PnKQOXOXJbuKM1v2qFqUHVpSLTbGwB64u76v8KZqUoAmp',
    'profile_avatar.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDIGs9auDB5GYh2dRttL_P2BogUAGHwq-XdNEGw-oTRAVx8Oy9t4SOALaSuDDrCX6qOShfzhuquUiaTw4iGDTZ5tP-o_dUKO4euu4IN_KSgbXErse9kXsVa2Hu9b-8qLKsHhHbV5flxkUmpshBai4QQzhEbYWMfjVgHql-oFBBv2MZ6SXrS6SPIkXGCXLb6rruZKwg7u9l0RdpKUDLwU-5giszQ9l55nOgi1KoUgKs',
    'hero_blossom.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuCn4rtbNtnkPlfjItGZZjEd-UbkZJ2QgpUn7Z9qk7yKvl5Ik9GVxXqzMS867wzoNt0S9mcGLJUsPXx-eiJ7ERnUUi8PHexOLhVsohPalv1CKA9wQiRO1lxQL5bWXhfy0G1yCbdINNp1RdGVuGJ6Q-iaHRa6qiJqfIkvyPPHO4-3pDdNmHr-NAeGFIwLPUIAjiA_bEq6XLxnN-PqLX6k1IZbLZ6ZdTsV58BTe7Zr27g',
    'hero_matcha.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDrAhKzjG5hlwv2GYln0-Fo3I2pK4Ap6Q_S3XyXSOykir1K7oBUZ7iu_1HughSj6aLezlPMGws4-EptEGcBSPncYSopsz57fZWguDTLZtNStLyUibPwDIiDJmmxADBLrR3sLgTC80C25ZL22eyX79FoYweR2a5q5gENxUyDZth_QMXy5SIHRVdHMuK4iWJN2ln_vlTP4wWZcZf_QS5E1I6O_nnKrZnEQcfyHF00uoY',
    'hero_terrarium.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuD5iLyWwLjVOmEZqUnIhqcGMf2JVcJHnMZokqiqLgt3PqkW5r6XjgPQhO7fBw1qRu-tsUqi-O0VoqonVd4L7iv9jIulpFsQsJbE_bGFGaPlgrTbYhN1XjE_n7S3reE4QvpRGp8_M6ZV8n6XCxpdTjZCSUgzFlNsj7aZSTAI4KDmq4_tw05bjqRIenslTlulRbkjyVwMWDIHomNFSl3UrkETB6P9wAn5atxYtYSbBTc',
    'settings_avatar.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuCg7qfdgEXZrGZcAQM0VxoSjQxukGbo4YaIq4rtVvLsHoR_SErrKFxy0lM2MhZ-hHaAhd1mYR1lWtEy2v7g1CIAC48UMcin-bnL5s9-rSOBfMkuT2kuj9EomQfi0VKYBBuoTs2ZBXQ0w3HDCXzYmW1UivH_O0HmMU3jbOXRFA4ADUb2QBUTfHU_zdjf6Ip3a_rKLJyh_wyzm1DIinVWHb0akCrOVe0jpLikJxjyBDU',
    'note_hydration_glass.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDnD7hNSDNACvQIDwkp6E88Tnn0zmn-BWjAtsS2IzAehgFB2Mu5vJenaUUDjlSQIShStS8GC8Ic4QpQ04I_ogEFbneg_6HyDtyPaxMRE5QTd90b8b3bX_iwTEDjJkq8C2f5mfFLxIVqohfTEdvfcVRQLN3u_iQ_WjEV74hH1oQ6oBKwD7VlRqwsNw0UGWK0w3ypnrnYkwdSbr2bEi9Ns3RkXK3U2eDqsgSAYv3oez4',
    'sanctuary_mug.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuAUoMob0T75otn-jJVHZrfE5H0vnpGKeRn7zTMGwvy-A68n_bgUtH9sH3piXvZO5Kn5TgicvkV6IDSHGu9q1I0dpjwSbY_InCUrB-nRcORIlhjxb02rQexc5YjIBnRXZw3Isull4fmcoIvrHVTIzkZAd9bmQI-wAPwNP5siHkqZycW5ir4uXtkSQnG1x7_Ss-ksU2g9aNQqFxd24Kh7clJiPL3qJ-L5F5ak65hK0f4',
    'sanctuary_moon.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuCf56Qkks65lTrpa_8Ocl5OCs0IWpqFITRb4cL3up5KBHvzRRNk-Ta8UIhMHUDR5v2DeESd4zTE6E29AAt3mtoQZcMdYNZeqoCZYJ6DgsE-OT6JAy_pp9Rt5XBKh5XlebnZFTPqujwM8Ya3dXunhFAELZwEZFwPDWPNcThvJMi2usgc38ugPim02S0M0EDWDx5ln5938L0JUEOmv1tCsEwwzZaVtQkysOVVAY3ciXk',
    'sanctuary_succulent.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDU6vPs7BJaVjjGSJ0xX1Q6IEGJtgQhd1l0LhZXeRvG-Rf0Zy9OPUlSZQfBig1tUNbqINvifmUPEIbimGInhMO2iaUwTskvrTISmYCH3O3OelqQMivfcJHjLDCMH4i5P_y-URkMDBt99xRDvOtvJSFLB_3ks9_NM917CIsNI5hW3aY9NasqF3thQivkDfADQ4Yzn17NenKvSQDvaYBEbSBqQQnfDeoPLXaKJ_jd3a4',
}

headers = {'User-Agent': 'Mozilla/5.0'}

for filename, url in images.items():
    dest = os.path.join(assets_dir, filename)
    print(f"Downloading {filename}...")
    try:
        req = urllib.request.Request(url, headers=headers)
        with urllib.request.urlopen(req) as resp, open(dest, 'wb') as f:
            f.write(resp.read())
        size = os.path.getsize(dest)
        print(f"  OK: {filename} ({round(size/1024, 1)} KB)")
    except Exception as e:
        print(f"  Error downloading {filename}: {e}")

print("All downloads finished!")
