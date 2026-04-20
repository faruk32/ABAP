@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBILL_HEAD_TY'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define root view entity ZI_ZBILL_HEAD_TY
  as select from zbill_head_ty

{
//      @UI.hidden: true
  key billheadid  as Billheadid,
  key billhead    as Billhead,
      billsubhead as Billsubhead

}
