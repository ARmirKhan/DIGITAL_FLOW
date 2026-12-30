__mapi_version__ = 2
__mapi_debug__   = 

# ----------------------------------------
# dedup controller
# If none nil, dedup is disabled at the
# coresponding level
# ----------------------------------------
__mapi_no_container_level_dedup__ = 
__mapi_no_item_level_dedup__ =

define assert-mapi-version
$(if $(filter $(strip $1),$(__mapi_version__)),		\
     ,							\
     $(error This is not mapi version $(strip $1),	\
             current version is $(__mapi_version__)))
endef

define mapi-debug
$(if $(strip $(__mapi_debug__)),$(info $1))
endef

mapi-debug-enter = $(if $(__mapi_debug__),$(info >> '$0' $(foreach i,1 2 3 4 5 6 7 8 9,$i='$($i)')))
mapi-debug-exit  = $(if $(__mapi_debug__),$(info << $0))

__null__ :=
__space__ := $(__null__) $(__null__)
define replace-space
$(subst $(__space__),$1,$2)
endef

__comma__ :=,
echo-args = $(info $(foreach i,0 1 2 3 4 5 6 7 8 9,$i='$($i)'))

define newline

endef

define not
$(strip $(if $1,,1))
endef

define find-in-list
$(strip $(filter $1,$2))
endef

define not-find-in-list
$(call not,$(call find-in-list,$1,$2))
endef

define string-eq
$(and $(findstring $(strip $1),$(strip $2)),$(findstring $(strip $2),$(strip $1)))
endef

define append-values-to-list
$(foreach s,$2,								\
          $(if $(and $(call not,$(strip $3)),				\
                     $(call find-in-list,$s,$($1))),			\
               $(error '$s' has already been in '$1':$($1)))		\
          $(eval $1 += $s))
endef

define reverse-list
$(strip $(if $1,$(call reverse-list,$(wordlist 2,$(words $1),$1)) $(firstword $1)))
endef

define dedup
$(strip 								\
$(eval __dedup_list__=)							\
$(if $(strip $2),							\
     $(eval __dedup_list__ := $1),					\
     $(foreach x,$1,							\
               $(if $(call not-find-in-list,$x,$(__dedup_list__)),	\
                    $(eval __dedup_list__ += $x))))			\
$(__dedup_list__))
endef

define __newline__


endef

define split-cmd
$(foreach obj,$2,$1 $(obj) $3 $(__newline__)	)
endef

define psuedo-hash
$(strip $(strip $1)___$(strip $2))
endef

define hash-set
$(if $(strip $3),							\
     $(call append-values-to-list,$(call psuedo-hash,$1,$2),$3,$4),	\
     $(warning Do not give me empty list on ($1,$2)))
endef

define hash-get
$($(call psuedo-hash,$1,$2))
endef

__mapi_containers__ = 
define declare-container
$(call append-values-to-list,__mapi_containers__,$(strip $1))
endef

define add
$(call container-checker,$(strip $2),$0)		\
$(call type-checker,$(strip $1),$0)			\
$(call hash-set,$(strip $2),$(strip $1),$(strip $3))
endef

define literal-add
$(call container-checker,$(strip $2),$0)				\
$(call type-checker,$(strip $1),$0)					\
$(call hash-set,$(strip $2),$(strip $1),$(strip $3),skip_dup_check)
endef

define container-checker
$(foreach c,$1,									\
   $(if $(call not-find-in-list,$c,$(__mapi_containers__)),			\
        $(error container-checker: $(__mapi_recursive_key__) '$c' does not exist from caller $2)))
endef

define container-checker-skip
$(foreach c,$1,									\
   $(if $(call not-find-in-list,$c,$(__mapi_containers__)),			\
        $(call declare-mod,$c)))
endef

__mapi_types__ = 
define type-checker
$(foreach t,$1,								\
   $(if $(call not-find-in-list,$t,$(__mapi_types__)),			\
        $(error Type '$t' does not exist from caller $2)))
endef

__mapi_recursive_key__ = 

# Use two-level implementation:
#  * outter level: set up temp variable, and dedup the result
#  * inner level:  recursively fetch containers 
define recursive-expand
$(eval __mapi_re_value__ :=)			\
$(call recursive-expand-int,$1,$2)		\
$(call dedup,$(__mapi_re_value__))
endef

# Inner level accepts lists of containers to be recursivly expand.
# For each fetched container, it is prepended to the temp variable
# '__mapi_re_value__' to construct a leaf-first ordered list.  
define recursive-expand-int
$(foreach h,$1,										\
     $(foreach c,$(call hash-get,$h,$(__mapi_recursive_key__)),				\
     $(if $(call not-find-in-list,$c,$h $2),						\
          $(eval __mapi_re_value__ += $(call recursive-expand-int,$c,$h $2) $c),	\
          $(error Recursive loop detected '$c' in '$h $2'))))
endef

define get
$(call dedup,							\
   $(call type-checker,$1,$0)					\
   $(call container-checker,$2,$0)				\
   $(if $(strip $1),$(foreach c,$(call recursive-expand,$2) $2,	\
                       $(call container-checker,$c,$0)		\
                       $(foreach t,$1,				\
                          $(call hash-get,$c,$t))),		\
        $(foreach c,$2,$(call recursive-expand,$(c))))		\
   $(__mapi_no_item_level_dedup__))
endef

define shallow-get
$(call dedup,								\
   $(call type-checker,$1,$0)						\
   $(call container-checker,$2,$0)					\
   $(if $(strip $1),							\
        $(foreach c,$2,							\
                  $(foreach t,$1,					\
                            $(call container-checker,$c,$0)		\
                            $(call hash-get,$c,$t))),			\
        $(foreach c,$2,							\
                  $(call container-checker,$c,$0)			\
                  $(call hash-get,$c,$(__mapi_recursive_key__)))	\
           $(if $(strip $3),,$2)),					\
   $(__mapi_no_item_level_dedup__))
endef

define shallow-nonempty-get
$(strip 							\
  $(if $(call shallow-get,$1,$2),				\
       $(call shallow-get,$1,$2),				\
       $(if $(strip $3),$3,$(error $0,$1,$2:no default value))))
endef

define nonempty-get
$(strip									\
  $(if $(call get,$1,$2),						\
       $(call get,$1,$2),						\
       $(if $(strip $3),$3,$(error $0,$1,$2:no default value))))
endef

define literal-get
$(strip $(call type-checker,$1,$0) $(call container-checker,$2,$0)	\
   $(if $(strip $1),							\
        $(foreach t,$1,							\
                  $(foreach c,$(call recursive-expand,$2),		\
                            $(call container-checker,$c,$0)		\
                            $(call hash-get,$c,$t))),			\
        $(foreach c,$(call recursive-expand,$2),			\
                  $(call container-checker,$c,$0)			\
                  $(call hash-get,$c,$(__mapi_recursive_key__)))))
endef

define qualify-container
$(strip												\
$(or $(and $(call not,$(strip $2)$(strip $3))),							\
     $(and $(strip $2),										\
           $(call not,$(strip $3)),								\
           $(strip $(call type-checker,$2,$0)$(call hash-get,$1,$(strip $2)))),			\
     $(and $(call not,$(strip $2)),								\
           $(strip $3),										\
           $(call not,$(strip $(call type-checker,$3,$0)$(call hash-get,$1,$(strip $3))))),	\
     $(and $(strip $2),										\
           $(strip $3),										\
           $(call string-eq,$3,$(call type-checker,$2,$0)$(call hash-get,$1,$(strip $2))))))
endef

define get-qualified-container
$(call dedup,										\
   $(foreach c,$(if $(strip $2),$(call recursive-expand,$1)) $(if $(strip $5),,$1),	\
       $(if $(call qualify-container,$c,$3,$4),$c)),					\
   $(__mapi_no_container_level_dedup__))
endef

define qget
$(call dedup,										\
   $(call type-checker,$1,$0)								\
   $(call container-checker,$2,$0)							\
   $(if $(strip $1),$(foreach c,$(call get-qualified-container,$2,recursive,$3,$4,$5),	\
                       $(call container-checker,$c,$0)					\
                       $(foreach t,$1,							\
                          $(call hash-get,$c,$t))),					\
        $(call get-qualified-container,$2,recursive,$3,$4,$5)),				\
   $(__mapi_no_item_level_dedup__))
endef

define literal-qget
$(strip $(call type-checker,$1,$0) $(call container-checker,$2,$0)			\
       $(foreach t,$1,									\
                 $(foreach c,$(call get-qualified-container,$2,recursive,$3,$4),	\
                           $(call container-checker,$c,$0)				\
                           $(call hash-get,$c,$t))))
endef

define shallow-qget
$(call dedup,											\
   $(call type-checker,$1,$0)									\
   $(call container-checker,$2,$0)								\
   $(if $(strip $1),										\
        $(foreach t,$1,$(if $(call qualify-container,$2,$3,$4),$(call hash-get,$2,$t))),	\
        $(foreach c,										\
                  $(call container-checker,$c,$0)						\
                  $(call hash-get,$2,$(__mapi_recursive_key__)) $(if $(strip $5),,$2),		\
                  $(if $(call qualify-container,$c,$3,$4),$c))),				\
       $(__mapi_no_item_level_dedup__))
endef

define mapi-setup
$(eval __mapi_types__ := $1)							\
$(if $(strip $2),								\
     $(eval __mapi_recursive_key__ := $2),					\
     $(eval __mapi_recursive_key__ := $(firstword $1)))				\
$(eval __mapi_no_container_level_dedup__ := $3)					\
$(eval __mapi_no_item_level_dedup__ := $4)					\
$(eval declare-$(__mapi_recursive_key__) = $$(call declare-container,$$1))
endef

rawcode = 
.PHONY : mapi/echo
mapi/echo :
	@echo "$(rawcode)"| sed -r -e 's/ /\n/g'

__mapi_single_line_list__ = 
pattern = .*


# shallow_mode = 
.PHONY : mapi/ls
mapi/ls :
	@$(foreach m,$(__mapi_containers__),$(if $(strip $(shell echo $m | egrep '$(pattern)')),echo $m | egrep --color=always '$(pattern)'; $(foreach t,$(if $(strip $(type)),$(type),$(__mapi_types__)),echo "[$t]";echo $(if $(shallow_mode),$(call shallow-get,$t,$m),$(call get,$t,$m)) $(if $(strip $(__mapi_single_line_list__)),;,| sed -r -e 's/ /\n/g';)echo;)))


.PHONY : mapi/ls-R
mapi/ls-R :
	@$(foreach m,$(__mapi_containers__),$(if $(strip $(shell echo $m | egrep '$(pattern)')),echo $m | egrep --color=always '$(pattern)'; $(foreach t,$(type),echo "[$t]";echo $(call get,$t,$m) $(if $(strip $(__mapi_single_line_list__)),;,| sed -r -e 's/ /\n/g';)echo;)))


define mapi-find
$(eval ct := )								\
$(foreach c,$(__mapi_containers__),					\
          $(foreach t,$(if $(strip $(type)),$(type),$(__mapi_types__)),	\
                    $(if $(filter $1,$(call shallow-get,$t,$c)),	\
                         $(eval ct += $c/$t))))				\
$(ct)
endef

.PHONY : mapi/find
mapi/find :
	@echo "'$(pattern)' appears in following $(__mapi_recursive_key__)/types:"
	@echo $(call mapi-find,$(pattern))



.PHONY : mapi/grep
mapi/grep :
	@$(foreach c,$(__mapi_containers__),								\
                   $(foreach t,$(if $(strip $(type)),$(type),$(__mapi_types__)),			\
                             $(if $(strip $(shell echo $(call shallow-get,$t,$c) | grep '$(pattern)')),	\
                                  echo [$c/$t];								\
                                  $(foreach f,$(call shallow-get,$t,$c),				\
                                            $(if $(strip $(shell echo $f | grep '$(pattern)')),		\
                                                 echo $f | grep --color=always '$(pattern)';))		\
                                  echo "";)))
	@echo "grep '$(pattern)' in $(if $(strip $(type)),'$(type)',all types) done."


.PHONY : mapi/dump
mapi/dump :
#	@$(foreach t,$(if $(strip $(type)),$(type),$(__mapi_types__)),call split-cmd,echo,$(call get,$(__mapi_types__),rdm tdm))

.PHONY : mapi/show_stdcell_lib
