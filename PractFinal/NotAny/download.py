import requests


for i in range(1, 200):
    url = 'https://picsum.photos/256'
    
    res = requests.get(url)
    
    with open('256x256_' + str(i) + '.jpg','wb') as f:
        f.write(res.content)
        print("Downloaded image: " + str(i))
        
    

