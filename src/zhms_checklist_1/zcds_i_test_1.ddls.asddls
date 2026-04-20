@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'INTERFACE CDS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #X
define root view entity ZCDS_I_TEST_1 as select from ztest_1

{
    key zuid as Zuid,
     idcard as Idc,
    name as Name,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged
   
    
}
