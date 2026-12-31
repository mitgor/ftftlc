/* Separate Xtensa test harness. Link the same uninstrumented codec object. */
typedef unsigned U;
extern U examples[], gz_encode(U*,U,U*,U*), gz_decode(U*,U,U*,U*);
U output[0x3008], finished;
static U packed[2050], decoded[1026], scratch[1026];
void run(void) {
    U *p = examples, *end = p + 1;
    U count = *p++;
    for (U j=0; j<count; ++j) {
        U len=*p++, size=*p++;
        U *in=p, *expected=p+((len+3)>>2);
        end=expected+((size+3)>>2);
        for (U k=0; k<2050; ++k) packed[k]=0xa5a5a5a5;
        for (U k=0; k<1026; ++k) scratch[k]=decoded[k]=0xa5a5a5a5;
        U n=gz_encode(in,len,packed+1,scratch+1);
        U ok = n==size;
        for (U k=0; k<size; ++k) ok &= ((unsigned char*)(packed+1))[k]==((unsigned char*)expected)[k];
        ok &= gz_decode(packed+1,size,decoded+1,scratch+1)==1;
        for (U k=0; k<len; ++k) ok &= ((unsigned char*)(decoded+1))[k]==((unsigned char*)in)[k];
        ((unsigned char*)(packed+1))[size-8]^=1;
        ok &= gz_decode(packed+1,size,decoded+1,scratch+1)==0;
        ok &= packed[0]==0xa5a5a5a5 && packed[2049]==0xa5a5a5a5;
        ok &= scratch[0]==0xa5a5a5a5 && scratch[1025]==0xa5a5a5a5;
        ok &= decoded[0]==0xa5a5a5a5 && decoded[1025]==0xa5a5a5a5;
        output[j]=ok;
        p=end;
    }
    *(volatile U*)&finished=0x1234;
}
