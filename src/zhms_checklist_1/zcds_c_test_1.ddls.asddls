@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CONSUME CDS'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZCDS_C_TEST_1 
provider contract transactional_query
as projection on ZCDS_I_TEST_1
{
    key Zuid,
     Idc,
    Name,
    Zlcllastchanged,
   Zlastchanged 
}
