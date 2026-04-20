@ObjectModel.query.implementedBy: 'ABAP:ZCL_FORMAPP_QUARY'
@EndUserText.label: 'Test'
define custom entity  ztest_preview
//  with parameters 
//    document : zcard
{
    key hsn : zchar10;
    formbase64 : ze_xstring;
    
}
