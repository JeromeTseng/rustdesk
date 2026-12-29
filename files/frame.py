import rd,sys,message_pb2 as pb,subprocess
c=rd.Conn(); 
try: c.log_in()
except Exception as e: print('login FAILED',e); sys.exit()
import time
data=[];end=time.time()+20
while time.time()<end:
    try: m=c.recv(0.5)
    except TimeoutError: continue
    except EOFError: print('closed',c.end); break
    if m.WhichOneof('union')=='video_frame':
        v=m.video_frame; k=v.WhichOneof('union'); f=getattr(v,k)
        for x in f.frames: data.append((k,x.data,x.key))
print('frames',len(data),'kind',data[0][0] if data else None,'sizes',[len(d[1]) for d in data[:8]])
if data:
    import struct
    o=open('/tmp/%s.ivf'%sys.argv[1],'wb'); o.write(b'DKIF'+struct.pack('<HH4sHHIIII',0,32,b'VP80' if data[0][0].startswith('vp8') else b'VP90',1920,1080,30,1,len(data),0))
    for i,d in enumerate(data): o.write(struct.pack('<IQ',len(d[1]),i)+d[1])
