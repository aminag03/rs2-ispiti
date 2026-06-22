using eCommerce.Model.Requests;
using FluentValidation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Validators
{
    public class CartUpsertValidator : AbstractValidator<CartUpsertRequest>
    {
        public CartUpsertValidator()
        {
            RuleFor(x => x.UserId).GreaterThan(0);
        }
    }
}
