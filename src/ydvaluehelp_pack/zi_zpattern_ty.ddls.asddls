@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZPATTERN_TY'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_ZPATTERN_TY as select from zpattern_ty

{
    key pid as Pid,
    pattern as Pattern
 
}
