CLASS lhc_zhims_i_cafe_menu DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR zhims_i_cafe_menu
        RESULT result,
      setcuky FOR DETERMINE ON MODIFY
        IMPORTING keys FOR zhims_i_cafe_menu~setcuky.
ENDCLASS.

CLASS lhc_zhims_i_cafe_menu IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
  METHOD setcuky.
    READ ENTITIES OF zhims_i_cafe_menu IN LOCAL MODE
       ENTITY zhims_i_cafe_menu  ALL FIELDS WITH
       CORRESPONDING #( keys ) RESULT DATA(menu_data).
    DATA(lv_cuky) = 'INR'.
    MODIFY ENTITIES OF zhims_i_cafe_menu IN LOCAL MODE
    ENTITY zhims_i_cafe_menu UPDATE FIELDS ( cukyfield )
    WITH VALUE #( FOR ls_menu IN menu_data  (
                    %tky = ls_menu-%tky
                    cukyfield = lv_cuky

                    %control = VALUE #(
                    cukyfield = if_abap_behv=>mk-on

                     ) ) ).
  ENDMETHOD.

ENDCLASS.
