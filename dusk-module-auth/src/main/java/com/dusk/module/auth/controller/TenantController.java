package com.dusk.module.auth.controller;

import com.dusk.common.core.annotation.AllowAnonymous;
import com.dusk.common.core.annotation.Authorize;
import com.dusk.common.core.auth.authentication.LoginUserIdContextHolder;
import com.dusk.common.core.controller.CruxBaseController;
import com.dusk.common.core.dto.EntityDto;
import com.dusk.common.core.dto.PagedAndSortedInputDto;
import com.dusk.common.core.dto.PagedResultDto;
import com.dusk.common.core.exception.BusinessException;
import com.dusk.common.core.model.UserContext;
import com.dusk.common.core.tenant.TenantContextHolder;
import com.dusk.common.core.utils.MapperUtil;
import com.dusk.module.auth.authorization.TenantAuthProvider;
import com.dusk.module.auth.common.manage.TokenAuthManager;
import com.dusk.module.auth.common.util.LoginUtils;
import com.dusk.module.auth.dto.tenant.*;
import com.dusk.module.auth.dto.user.GetUsersInput;
import com.dusk.module.auth.dto.user.UserListDto;
import com.dusk.module.auth.entity.Tenant;
import com.dusk.module.auth.entity.User;
import com.dusk.module.auth.mapper.TenantMapper;
import com.dusk.module.auth.mapper.UserMapper;
import com.dusk.module.auth.service.ITenantService;
import com.dusk.module.auth.service.IUserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.Parameters;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.annotation.Resource;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.springframework.beans.BeanUtils;
import org.springframework.data.domain.Page;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.List;

/**
 * @author kefuming
 * @date 2020-04-30 9:39
 */
@RestController
@RequestMapping("tenant")
@Tag(name = "Tenant", description = "租户")
@Authorize(TenantAuthProvider.PAGES_TENANTS)
public class TenantController extends CruxBaseController {
    private final TenantMapper mapper = TenantMapper.INSTANCE;
    private final UserMapper userMapper = UserMapper.INSTANCE;
    @Resource
    private ITenantService tenantService;
    @Resource
    private IUserService userService;
    @Resource
    private TokenAuthManager tokenAuthManager;

    /**
     * 查询租户列表
     *
     * @param input
     * @return
     */
    @Operation(summary = "查询租户列表")
    @GetMapping("getTenants")
    public PagedResultDto<TenantListDto> getTenants(GetTenantsInput input) {
        Page<Tenant> page = tenantService.getTenants(input);
        return MapperUtil.mapToPagedResultDto(page, mapper::toListDto);
    }

    /**
     * 创建租户
     *
     * @param input
     * @return
     */
    @PostMapping("createTenant")
    @Operation(summary = "创建租户")
    @Authorize(TenantAuthProvider.PAGES_TENANTS_CREATE)
    public void createTenant(@Valid @RequestBody CreateTenantInput input) {
        tenantService.createTenantWithDefaultSettings(input);
    }

    /**
     * 根据租户id获取租户信息
     *
     * @param entityDto
     * @return
     */
    @GetMapping("getTenantForEdit")
    @Operation(summary = "获取租户信息进行编辑")
    @Authorize(TenantAuthProvider.PAGES_TENANTS_EDIT)
    public TenantEditDto getTenantForEdit(EntityDto entityDto) {
        Tenant tenant = tenantService.findById(entityDto.getId()).orElseThrow(() -> new BusinessException("未找到相应的租户信息！"));
        return mapper.toEditDto(tenant);
    }

    /**
     * 更新租户
     *
     * @param editDto
     * @return
     */
    @PutMapping("updateTenant")
    @Operation(summary = "更新租户")
    @Authorize(TenantAuthProvider.PAGES_TENANTS_EDIT)
    public void updateTenant(@Valid @RequestBody TenantEditDto editDto) {
        tenantService.updateTenant(editDto);
    }

    /**
     * 根据id删除租户
     *
     * @param entityDto
     * @return
     */
    @DeleteMapping("deleteTenant")
    @Operation(summary = "删除租户")
    @Authorize(TenantAuthProvider.PAGES_TENANTS_DELETE)
    public void deleteTenant(@RequestBody EntityDto entityDto) {
        tenantService.deleteTenant(entityDto.getId());
    }

    @GetMapping("isTenantAvailable")
    @Operation(summary = "租户是否可用")
    @AllowAnonymous
    public IsTenantAvailableOutput isTenantAvailable(IsTenantAvailableInput input) {
        return tenantService.isTenantAvailable(input);
    }

    @GetMapping("{tenantId}/user/list")
    @Operation(summary = "获取指定租户用户列表")
    @Parameters({@Parameter(name = "filter", description = "模糊查找[姓名、账号、电子邮箱、手机号、角色名]")})
    public PagedResultDto<UserListDto> getTenantUserList(@PathVariable("tenantId") Long tenantId, String filter, PagedAndSortedInputDto pageReq) {
        GetUsersInput input = new GetUsersInput();
        BeanUtils.copyProperties(pageReq, input);
        input.setFilter(filter);
        TenantContextHolder.setTenantId(tenantId);
        try {
            Page<User> page = userService.getUsers(input);
            List<UserListDto> list = MapperUtil.mapList(page.getContent(), userMapper::toListDto, (s, t) -> {
                if (s.getLockoutEndDateUtc() != null && s.getLockoutEndDateUtc().isAfter(LocalDateTime.now(ZoneId.systemDefault()))) {
                    t.setLock(true);
                }
            });
            return new PagedResultDto<>(page.getTotalElements(), list);
        } finally {
            TenantContextHolder.clear();
        }
    }

    @PostMapping("host/impersonation")
    @Operation(summary = "宿主以租户用户登录")
    @Authorize(TenantAuthProvider.PAGES_TENANTS_IMPERSONATION)
    public String hostTenantImpersonation(@Parameter(description = "租户ID", required = true) @RequestParam("tenantId") @NotNull(message = "租户ID不能为空") Long tenantId,
                                          @Parameter(description = "租户用户ID", required = true) @RequestParam("userId") @NotNull(message = "租户用户ID不能为空") Long userId) {
        Long hostUserId = LoginUserIdContextHolder.getUserId();
        TenantContextHolder.setTenantId(tenantId);
        try {
            User user = userService.getUserById(userId);
            userService.checkUserValid(user);
            UserContext userContext = LoginUtils.getUserContextByUser(user);
            userContext.setHostUserId(hostUserId);
            return tokenAuthManager.generateToken(userContext);
        } finally {
            TenantContextHolder.clear();
        }
    }

    @PostMapping("host/impersonation-other")
    @Operation(summary = "宿主以租户用户登录时-切换至其他用户登录")
    public String hostTenantImpersonationOther(@Parameter(description = "租户用户ID", required = true) @RequestParam("userId") @NotNull(message = "租户用户ID不能为空") Long userId) {
        UserContext context = getCurrentUser();
        if (context.isHostImpersonation()) {
            User user = userService.getUserById(userId);
            userService.checkUserValid(user);
            UserContext userContext = LoginUtils.getUserContextByUser(user);
            userContext.setHostUserId(context.getHostUserId());
            return tokenAuthManager.generateToken(userContext);
        } else {
            throw new BusinessException("当前不是宿主登录租户");
        }
    }


    @GetMapping("host/impersonation-back")
    @Operation(summary = "宿主以租户用户登录后返回到宿主")
    public String backToHost() {
        UserContext context = getCurrentUser();
        if (context.isHostImpersonation()) {
            Long hostUserId = context.getHostUserId();
            TenantContextHolder.clear();    // 清除当前租户上下文
            User user = userService.getUserById(hostUserId);
            userService.checkUserValid(user);
            UserContext userContext = LoginUtils.getUserContextByUser(user);
            return tokenAuthManager.generateToken(userContext);
        } else {
            throw new BusinessException("当前不是宿主登录租户");
        }
    }

    @PostMapping("host/change-password")
    @Operation(summary = "宿主修改租户管理员密码")
    @Authorize(TenantAuthProvider.PAGES_TENANTS_CHANGEPASSWORD)
    public void changeTenantAdminPasswordByHost(@Parameter(description = "租户ID", required = true) @RequestParam("tenantId") @NotNull(message = "租户ID不能为空") Long tenantId,
                                                @Parameter(description = "租户管理员重置密码", required = true) @RequestParam("newPwd") @NotNull(message = "密码不能为空") String newPwd) {
        userService.changeAdminPasswordByHost(tenantId, newPwd);
    }
}
