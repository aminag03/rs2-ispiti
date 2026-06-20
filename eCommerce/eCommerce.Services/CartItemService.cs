using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using FluentValidation;
using MapsterMapper;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services
{
    public class CartItemService
    : BaseCRUDService<CartItem, CartItemResponse, CartItemSearchObject, CartItemUpsertRequest, CartItemUpsertRequest>,
        ICartItemService
    {
        private const string AdminRole = "Admin";

        private readonly IAuthenticatedUserAccessor _userAccessor;

        public CartItemService(
            ECommerceDbContext dbContext,
            IMapper mapper,
            IValidator<CartItemUpsertRequest> upsertValidator,
            IAuthenticatedUserAccessor userAccessor)
            : base(dbContext, mapper, upsertValidator, upsertValidator)
        {
            _userAccessor = userAccessor;
        }

        protected override IEnumerable<CartItem> ApplyFilters(IEnumerable<CartItem> query, CartItemSearchObject? search)
        {
            if (search?.ProductId.HasValue == true)
            {
                query = query.Where(r => r.ProductId == search.ProductId.Value);
            }

            if (search?.CartId.HasValue == true)
            {
                query = query.Where(r => r.CartId == search.CartId.Value);
            }

            return query;
        }
    }
}
