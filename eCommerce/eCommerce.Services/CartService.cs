using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using FluentValidation;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services
{
    public class CartService
    : BaseCRUDService<Cart, CartResponse, CartSearchObject, CartUpsertRequest, CartUpsertRequest>,
        ICartService
    {
        private const string AdminRole = "Admin";

        private readonly IAuthenticatedUserAccessor _userAccessor;

        public CartService(
            ECommerceDbContext dbContext,
            IMapper mapper,
            IValidator<CartUpsertRequest> upsertValidator,
            IAuthenticatedUserAccessor userAccessor)
            : base(dbContext, mapper, upsertValidator, upsertValidator)
        {
            _userAccessor = userAccessor;
        }

        protected override IEnumerable<Cart> ApplyFilters(IEnumerable<Cart> query, CartSearchObject? search)
        {
            if (_userAccessor.IsInRole(AdminRole))
            {
                if (search?.UserId.HasValue == true)
                {
                    query = query.Where(r => r.UserId == search.UserId.Value);
                }
            }
            else
            {
                var userId = _userAccessor.GetUserId();
                if (userId.HasValue)
                {
                    query = query.Where(r => r.UserId == userId.Value);
                }
            }

            return query;
        }

        public async Task<CartResponse> GetByUserId(int userId)
        {
            var cart = await _dbContext.Carts.Where(c => c.UserId == userId).FirstOrDefaultAsync();
            if (cart == null)
            {
                return null;
            }

            return new CartResponse
            {
                Id = cart.Id,
                UserId = cart.UserId,
                CreatedAt = cart.CreatedAt,
                UpdatedAt = cart.UpdatedAt,
                SessionId = cart.SessionId,
                CartItems = _dbContext.CartItems.Where(c => c.CartId == cart.Id).Select(c => new CartItemResponse
                {
                    Id = c.Id,
                    CartId = c.CartId,
                    ProductId = c.ProductId,
                    AddedAt = c.AddedAt,
                    UpdatedAt = c.UpdatedAt,
                    Quantity = c.Quantity
                }).ToList()
            };
        }
    }
}
