function f_i = create_linear_index_list(array3d, ilist, jlist, klist)
    isize = size(ilist, 2);
    jsize = size(jlist, 2);
    ksize = size(klist, 2);
    number_of_indices = isize * jsize * ksize;
    I = zeros(number_of_indices, 1);
    J = zeros(number_of_indices, 1);
    K = zeros(number_of_indices, 1);
    ind = 1;
    for mk = klist(1):klist(ksize)
        for mj = jlist(1):jlist(jsize)
            for mi = ilist(1):ilist(isize)
                I(ind) = mi;
                J(ind) = mj;
                K(ind) = mk;
                ind = ind + 1;
            end
        end
    end
    f_i = sub2ind(size(array3d), I, J, K);
end
